# Student Name: Ujjwal Poudel
# Student ID: <YOUR_ID>
# Module: UFCFES-30-1 - database connection helpers

import os
from dotenv import load_dotenv
from mysql.connector import pooling

# Load variables from .env into the environment
load_dotenv()

db_pool = pooling.MySQLConnectionPool(
    pool_name="flask_pool",
    pool_size=5,
    host=os.getenv("DB_HOST", "127.0.0.1"),
    port=int(os.getenv("DB_PORT", 3306)),
    user=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    database=os.getenv("DB_NAME")
)

def get_db_connection():
    return db_pool.get_connection()


