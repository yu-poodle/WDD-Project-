from flask import Flask, render_template, session, redirect, url_for, request, flash
from dotenv import load_dotenv
import os
from werkzeug.security import generate_password_hash, check_password_hash

from db import get_db_connection

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv('SECRET_KEY')

@app.route('/')
def hello():
    return render_template('index.html')

@app.route('/destinations')
def destinations():
    return render_template('destinations.html')

@app.route('/hotels')
def hotels():
    return render_template('hotels.html')

@app.route('/offers')
def offers():
    return render_template('offers.html')

@app.route('/about')
def about():
    return render_template('about.html')

@app.route('/login')
def login():
    return render_template('login.html')

@app.route("/register", methods=["GET", "POST"])
def register():
    
    if request.method == "POST":
        full_name = request.form["full_name"].strip()
        email = request.form["email"].strip().lower()
        phone = request.form.get("phone", "").strip() or None
        password = request.form["password"]
        confirm_password = request.form["confirm_password"]

        if password != confirm_password:
            flash("Passwords do not match.")
            return redirect(url_for("register"))

        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        try:
            cursor.execute("SELECT user_id FROM users WHERE email = %s", (email,))
            if cursor.fetchone():
                flash("An account with that email already exists.")
                return redirect(url_for("register"))

            pw_hash = generate_password_hash(password)
            cursor.execute(
                """
                INSERT INTO users (role_id, full_name, email, password_hash, phone, is_active)
                VALUES (%s, %s, %s, %s, %s, %s)
                """,
                (1, full_name, email, pw_hash, phone, 1),
            )
            conn.commit()
        finally:
            cursor.close()
            conn.close()

        flash("Account created Successfully! Please log in.")
        return redirect(url_for("login"))

    return render_template("register.html")

@app.route('/booking')
def booking():
    return render_template('booking.html')

@app.route('/receipt')
def receipt():
    return render_template('receipt.html')

@app.route('/bookings')
def bookings():
    return render_template('bookings.html')

@app.route('/account')
def account():
    return render_template('account.html')

@app.route('/admin')
def admin():
    return render_template('admin.html')

if __name__ == '__main__':
    app.run(debug=True)
