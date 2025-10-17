# routes.py
from flask import Flask, request, jsonify
from models import create_user, verify_user

app = Flask(__name__)

# Sign-up route
@app.route('/signup', methods=['POST'])
def signup():
    data = request.json
    username = data.get('username')
    email = data.get('email')
    password = data.get('password')

    if create_user(username, email, password):
        return jsonify({"message": "User created successfully"}), 201
    else:
        return jsonify({"message": "User creation failed"}), 400

# Login route
@app.route('/login', methods=['POST'])
def login():
    data = request.json
    email = data.get('email')
    password = data.get('password')

    user = verify_user(email, password)
    if user:
        return jsonify({"message": "Login successful", "user": user}), 200
    else:
        return jsonify({"message": "Invalid credentials"}), 401

if __name__ == '__main__':
    app.run(debug=True)
