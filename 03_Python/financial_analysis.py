import psycopg
from getpass import getpass

password = getpass("Enter PostgreSQL password: ")

with psycopg.connect(
    host="localhost",
    port=5432,
    dbname="financial_risk_analytics",
    user="postgres",
    password=password
) as conn:

    print("PostgreSQL connected successfully!")

    with conn.cursor() as cursor:

        cursor.execute("""
            SELECT COUNT(*)
            FROM analytics.loan_features;
        """)

        total_records = cursor.fetchone()[0]

        print(f"Total Loan Records: {total_records:,}")
