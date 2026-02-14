# # from flask import Flask, request, render_template, jsonify
# # import joblib
# # import numpy as np

# # app = Flask(__name__)

# # # Load trained model, scaler, polynomial features
# # model = joblib.load("model.pkl")
# # scaler = joblib.load("scaler.pkl")
# # poly = joblib.load("poly.pkl")

# # # Function to get BMI class
# # def bmi_class(bmi):
# #     if bmi < 18.5:
# #         return "Underweight"
# #     elif bmi < 25:
# #         return "Normal"
# #     elif bmi < 30:
# #         return "Overweight"
# #     elif bmi < 35:
# #         return "Obese Class 1"
# #     elif bmi < 40:
# #         return "Obese Class 2"
# #     else:
# #         return "Obese Class 3"

# # # Home page - render HTML
# # @app.route("/")
# # def home():
# #     return render_template("index.html")

# # # Predict route
# # @app.route("/predict", methods=["POST"])
# # def predict():
# #     try:
# #         data = request.get_json()
# #         age = float(data["age"])
# #         height = float(data["height"])
# #         weight = float(data["weight"])

# #         # Prepare input
# #         new_person = np.array([[age, height, weight]])
# #         new_person_scaled = scaler.transform(new_person)
# #         new_person_poly = poly.transform(new_person_scaled)

# #         # Predict
# #         pred_bmi = float(model.predict(new_person_poly)[0])
# #         pred_class = bmi_class(pred_bmi)

# #         return jsonify({
# #             "predicted_bmi": round(pred_bmi, 2),
# #             "bmi_class": pred_class
# #         })

# #     except Exception as e:
# #         return jsonify({"error": str(e)})

# # if __name__ == "__main__":
# #     # app.run(debug=True)
# #     app.run(host="0.0.0.0", port=5000, debug=True)

# from flask import Flask, request, jsonify
# from flask_cors import CORS
# import joblib
# import numpy as np

# app = Flask(__name__)
# CORS(app)  # 🔹 Allow requests from web

# model = joblib.load("model.pkl")
# scaler = joblib.load("scaler.pkl")
# poly = joblib.load("poly.pkl")

# @app.route("/predict", methods=["POST"])
# def predict():
#     data = request.get_json()
#     age = float(data["age"])
#     height = float(data["height"])
#     weight = float(data["weight"])

#     new_person = np.array([[age, height, weight]])
#     new_person_scaled = scaler.transform(new_person)
#     new_person_poly = poly.transform(new_person_scaled)
#     prediction = model.predict(new_person_poly)[0]

#     def bmi_class(bmi):
#         if bmi < 18.5:
#             return "Underweight"
#         elif bmi < 25:
#             return "Normal"
#         elif bmi < 30:
#             return "Overweight"
#         elif bmi < 35:
#             return "Obese Class 1"
#         elif bmi < 40:
#             return "Obese Class 2"
#         else:
#             return "Obese Class 3"

#     return jsonify({
#         "predicted_bmi": round(float(prediction), 2),
#         "bmi_class": bmi_class(prediction)
#     })

# if __name__ == "__main__":
#     app.run(host="0.0.0.0", port=5000, debug=True)



from flask import Flask, request, jsonify
from flask_cors import CORS
from flask_sqlalchemy import SQLAlchemy
import joblib
import numpy as np

app = Flask(__name__)
CORS(app)

# Database
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///users.db'
db = SQLAlchemy(app)

# ML files
model = joblib.load("model.pkl")
scaler = joblib.load("scaler.pkl")
poly = joblib.load("poly.pkl")

# -----------------------------
# User Table
# -----------------------------
class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100))
    email = db.Column(db.String(100), unique=True)
    password = db.Column(db.String(100))

with app.app_context():
    db.create_all()

# -----------------------------
# Signup API
# -----------------------------
@app.route("/signup", methods=["POST"])
def signup():
    data = request.get_json()

    name = data["name"]
    email = data["email"]
    password = data["password"]

    if User.query.filter_by(email=email).first():
        return jsonify({"message": "User already exists"})

    new_user = User(name=name, email=email, password=password)
    db.session.add(new_user)
    db.session.commit()

    return jsonify({"message": "Signup successful"})

# -----------------------------
# Login API
# -----------------------------
@app.route("/login", methods=["POST"])
def login():
    data = request.get_json()

    email = data["email"]
    password = data["password"]

    user = User.query.filter_by(email=email, password=password).first()

    if user:
        return jsonify({"message": "Login successful"})
    else:
        return jsonify({"message": "Invalid credentials"})

# -----------------------------
# Predict API
# -----------------------------
@app.route("/predict", methods=["POST"])
def predict():
    data = request.get_json()

    age = float(data["age"])
    height = float(data["height"])
    weight = float(data["weight"])

    new_person = np.array([[age, height, weight]])
    new_person_scaled = scaler.transform(new_person)
    new_person_poly = poly.transform(new_person_scaled)

    prediction = model.predict(new_person_poly)[0]

    def bmi_class(bmi):
        if bmi < 18.5:
            return "Underweight"
        elif bmi < 25:
            return "Normal"
        elif bmi < 30:
            return "Overweight"
        elif bmi < 35:
            return "Obese Class 1"
        elif bmi < 40:
            return "Obese Class 2"
        else:
            return "Obese Class 3"

    return jsonify({
        "predicted_bmi": round(float(prediction), 2),
        "bmi_class": bmi_class(prediction)
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)