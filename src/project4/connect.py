import psycopg2

DB_CONFIG = {
    "host":     "localhost",
    "port":     5432,
    "dbname":   "ecommerce_db",  
    "user":     "hiphip",       
    "password": "1101",  
}
 
 
def get_connection():
    conn = psycopg2.connect(**DB_CONFIG)
    return conn
 
 
def test_connection():
    try:
        conn = get_connection()
        cur = conn.cursor()
        cur.execute("SELECT version();")
        version = cur.fetchone()[0]
        print(f"Kết nối thành công!")
        print(f"PostgreSQL version: {version}")
        cur.close()
        conn.close()
    except Exception as e:
        print(f"Kết nối thất bại: {e}")
 
 
if __name__ == "__main__":
    test_connection()
 