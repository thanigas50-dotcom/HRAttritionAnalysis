import oracledb

conn = oracledb.connect(
    user="system",
    password="tiger",   # ← put your actual Oracle password here
    dsn="localhost:1521/orclroo"       # ← this is your correct service name
)

print("✅ Connected to Oracle successfully!")
conn.close()