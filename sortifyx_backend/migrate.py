import sqlite3
con = sqlite3.connect('instance/sortifyx.db')   # adjust path if your db is elsewhere
con.execute("ALTER TABLE users ADD COLUMN reset_requested BOOLEAN DEFAULT 0")
con.execute("ALTER TABLE users ADD COLUMN reset_requested_at DATETIME")
con.commit()
con.close()
print("Columns added.")