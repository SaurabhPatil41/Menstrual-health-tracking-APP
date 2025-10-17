import mysql.connector
from mysql.connector import Error
from werkzeug.security import generate_password_hash, check_password_hash
from flask import Flask, request, jsonify, session
from flask_cors import CORS
import numpy as np
import tensorflow as tf
import joblib
from datetime import datetime, timedelta
import openai
import os
import json  # Import JSON module for handling lists

# Load environment variables (ensure you set these in your system)
OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "saurabh47#")
DB_NAME = os.getenv("DB_NAME", "menstrual_cycle_app")

# Initialize Flask app
app = Flask(__name__)
CORS(app, supports_credentials=True)
app.secret_key = "menstruationCycle"  # Required for Flask sessions
# Load trained models
MODEL_DIR = "."  # Current directory
LSTM_MODEL_PATH = os.path.join(MODEL_DIR, "lstm_model.h5")
ARIMA_MODEL_PATH = os.path.join(MODEL_DIR, "arima_model.pkl")

model, arima_model = None, None

if os.path.exists(LSTM_MODEL_PATH):
    model = tf.keras.models.load_model(LSTM_MODEL_PATH)
    print("✅ LSTM Model Loaded Successfully!")
else:
    print("⚠️ Error: LSTM model not found!")

if os.path.exists(ARIMA_MODEL_PATH):
    arima_model = joblib.load(ARIMA_MODEL_PATH)
    print("✅ ARIMA Model Loaded Successfully!")
else:
    print("⚠️ Error: ARIMA model not found!")

# Function to connect to the MySQL database
def connect_db():
    return mysql.connector.connect(
        host="localhost",          # Adjust based on your MySQL setup
        user="root",               # MySQL username
        password="saurabh47#",     # MySQL password
        database="menstrual_cycle_app"   # The database to connect to
    )
    
# User Signup Endpoint
@app.route('/signup', methods=['POST'])
def signup():
    try:
        data = request.get_json()
        name, email, phone, password = data.get('name'), data.get('email'), data.get('phone'), data.get('password')

        if not name or not email or not password or not phone:
            return jsonify({'error': 'Missing fields'}), 400
        
        hashed_password = generate_password_hash(password)

        with connect_db() as connection:
            with connection.cursor() as cursor:
                cursor.execute(
                    "INSERT INTO users (name, email, phone, password) VALUES (%s, %s, %s, %s)", 
                    (name, email, int(phone), hashed_password)
                )
                connection.commit()

        return jsonify({'message': 'User registered successfully'}), 201
    
    except Error as err:
        if err.errno == 1062:
            return jsonify({'error': 'Email already exists'}), 409
        return jsonify({'error': 'Database error occurred'}), 500

# User Login Endpoint
@app.route('/login', methods=['POST'])
def login():
    try:
        data = request.get_json()
        email, password = data.get('email'), data.get('password')

        if not email or not password:
            return jsonify({'error': 'Missing email or password'}), 400

        with connect_db() as connection:
            with connection.cursor(dictionary=True) as cursor:
                cursor.execute("SELECT * FROM users WHERE email = %s", (email,))
                user = cursor.fetchone()

        if user and check_password_hash(user['password'], password):
            session['user_id'] = user['id']  # Store user ID in session

            print(f"✅ Login Successful: User ID -> {session['user_id']}")  # 🛠 Debugging

            return jsonify({"message": "Login successful", "user_id": session["user_id"]}), 200  # ✅ RETURN FIXED

        print("❌ Invalid email or password")  # 🛠 Debugging
        return jsonify({'error': 'Invalid email or password'}), 401  # ✅ Moved inside if-else

    except Error as e:
        print(f"⚠️ Database error: {e}")  # 🛠 Debugging
        return jsonify({'error': 'Database error occurred'}), 500

# Fetch News, Video Suggestions, and Data Logs
@app.route('/api/data', methods=['GET'])
def get_data():
    try:
        with connect_db() as connection:
            with connection.cursor(dictionary=True) as cursor:
                cursor.execute("SELECT title, description FROM news")
                news = cursor.fetchall()

                cursor.execute("SELECT title, url FROM video_suggestions")
                video_suggestions = cursor.fetchall()

                cursor.execute("SELECT title, value FROM data_logs")
                data_logs = cursor.fetchall()

        return jsonify({
            "news": news,
            "videoSuggestions": video_suggestions,
            "dataLogs": data_logs,
        })

    except Error:
        return jsonify({'error': 'Database error occurred'}), 500

# Save User Profile

@app.route('/saveProfile', methods=['POST'])
def save_profile():
    try:
        data = request.get_json()
        print("Received Data:", data)  # Debugging print statement

        required_fields = ['name', 'age', 'weight', 'height', 'cycleLength', 'lastPeriodDate', 'cycleHistory']
        if not all(field in data for field in required_fields):
            return jsonify({"error": "Missing required fields"}), 400

        # Convert cycleHistory list into a JSON string
        cycle_history_json = json.dumps(data['cycleHistory'])

        with connect_db() as connection:
            with connection.cursor() as cursor:
                sql_query = """
                    INSERT INTO user_data (user_id, name, age, weight, height, cycleLength, lastPeriodDate, cycleHistory)
                    VALUES (%s,%s, %s, %s, %s, %s, %s, %s)
                """
                values = (
                    data['user_id'], data['name'], data['age'], data['weight'], data['height'], 
                    data['cycleLength'], data['lastPeriodDate'], cycle_history_json
                )

                cursor.execute(sql_query, values)
                connection.commit()

        return jsonify({"message": "Profile data saved successfully!"}), 200

    except Error as e:
        print(f"Database Error: {str(e)}")  # Log error in console
        return jsonify({"error": f"Failed to save profile data: {str(e)}"}), 500

    except Exception as e:
        print(f"Unexpected Error: {str(e)}")  # Catch other exceptions
        return jsonify({"error": f"Unexpected error: {str(e)}"}), 500

# AI Chatbot
@app.route('/chat', methods=['POST'])
def chat():
    if not OPENAI_API_KEY:
        return jsonify({'error': 'OpenAI API key is not set'}), 500

    data = request.get_json()
    user_message = data.get('message')

    if not user_message:
        return jsonify({'error': 'Message cannot be empty'}), 400

    openai.api_key = OPENAI_API_KEY

    try:
        response = openai.ChatCompletion.create(
            model="gpt-3.5-turbo",
            messages=[{"role": "user", "content": user_message}],
            max_tokens=150,
            temperature=0.7,
        )

        ai_response = response['choices'][0]['message']['content'].strip()
        return jsonify({'response': ai_response})

    except Exception as e:
        return jsonify({'error': f"AI Chat error: {str(e)}"}), 500

@app.route('/predict_cycle', methods=['POST'])
def predict_cycle():
    try:
        data = request.get_json()
        print("🔹 Received Data:", data)  # Debugging

        user_id = data.get('id')  # Change 'uid' to 'id'

        if not user_id:
            return jsonify({'error': 'User ID required'}), 402

        # Fetch last 6 months cycle data from DB
        connection = connect_db()
        cursor = connection.cursor(dictionary=True)
        cursor.execute("""
            SELECT cycleLength, cycleHistory, lastPeriodDate
            FROM user_data 
            WHERE user_id = %s ORDER BY lastPeriodDate DESC LIMIT 1
        """, (user_id,))
        history_data = cursor.fetchone()
        cursor.close()
        connection.close()

        print("🔹 Database Query Result:", history_data)  # Debugging

        if not history_data or not history_data['cycleHistory']:
            return jsonify({'error': 'Insufficient data (min 6 months required)'}), 403

        # Extract last period date
        last_period_date = history_data['lastPeriodDate']

        # Extract cycle durations from cycleHistory JSON array
        cycle_history = json.loads(history_data['cycleHistory'])
        cycle_lengths = [entry['duration'] for entry in cycle_history]

        if len(cycle_lengths) < 6:
            return jsonify({'error': 'Insufficient data (min 6 months required)'}), 403

        # **LSTM Prediction**
        lstm_input = np.array(cycle_lengths).reshape(1, 6, 1)
        predicted_lstm_length = model.predict(lstm_input)[0][0] if model else cycle_lengths[-1]

        # **ARIMA Prediction**
        predicted_arima_length = predicted_lstm_length
        if arima_model:
            try:
                predicted_arima_length = arima_model.forecast(steps=1)[0]
            except Exception as arima_error:
                print(f" ARIMA Model Error: {arima_error}")

        # **Final Prediction: Weighted Combination**
        final_predicted_length = (0.7 * predicted_lstm_length) + (0.3 * predicted_arima_length)
        predicted_start_date = last_period_date + timedelta(days=int(final_predicted_length))
        predicted_end_date = predicted_start_date + timedelta(days=5)

        print("🔹 Final Predicted Length:", final_predicted_length)  # Debugging

        # Store prediction in DB
        connection = connect_db()
        cursor = connection.cursor()
        cursor.execute("DELETE FROM cycle_predictions WHERE id = %s", ((user_id),))
        cursor.execute("""
            INSERT INTO cycle_predictions  (id, predicted_start_date, predicted_end_date, 
            predicted_cycle_length, confidence_score, model_used, cycle_type, created_at, updated_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, NOW(), NOW())
        """, (user_id, predicted_start_date, predicted_end_date, (int(final_predicted_length)), 0.9, "LSTM + ARIMA", "Regular"))
        connection.commit()
        cursor.close()
        connection.close()

        return jsonify({
            'predictedCycleLength': round(final_predicted_length, 2),
            'predictedStartDate': predicted_start_date.strftime("%Y-%m-%d"),
            'predictedEndDate': predicted_end_date.strftime("%Y-%m-%d"),
        })

    except Exception as e:
        print(f" Error: {str(e)}")  # Debugging
        return jsonify({'error': f'Prediction error: {str(e)}'}), 500


# Run Flask App
if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
