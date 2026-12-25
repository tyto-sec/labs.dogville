import os
import psycopg2
import psycopg2.extras
from flask import Flask, request, redirect, url_for, render_template, Response

DB = dict(
    host=os.environ.get("DB_HOST", "db"),
    dbname=os.environ.get("DB_NAME", "dogville"),
    user=os.environ.get("DB_USER", "dogville"),
    password=os.environ.get("DB_PASSWORD", "dogville_db_pass"),
)

app = Flask(__name__)


def get_conn():
    return psycopg2.connect(**DB, cursor_factory=psycopg2.extras.RealDictCursor)


def query(sql, params=(), one=False):
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            rows = cur.fetchall()
        conn.commit()
        if one:
            return rows[0] if rows else None
        return rows
    finally:
        conn.close()


def execute(sql, params=()):
    conn = get_conn()
    try:
        with conn.cursor() as cur:
            cur.execute(sql, params)
        conn.commit()
    finally:
        conn.close()


@app.route("/")
def index():
    return render_template("home.html")


@app.route("/book", methods=["GET", "POST"])
def book():
    if request.method == "POST":
        execute(
            "INSERT INTO appointments (name,email,pet_name,service,slot) VALUES (%s,%s,%s,%s,%s)",
            (
                request.form.get("name", ""),
                request.form.get("email", ""),
                request.form.get("pet_name", ""),
                request.form.get("service", ""),
                request.form.get("slot", ""),
            ),
        )
        return redirect(url_for("book"))
    return render_template("book.html")


@app.route("/api/appointments")
def api_appointments():
    rows = query("SELECT id, name, pet_name, service, slot FROM appointments ORDER BY id")
    return {"appointments": [dict(r) for r in rows]}


@app.route("/staff")
def staff():
    rows = query("SELECT name, role, note FROM staff ORDER BY id")
    return render_template("staff.html", staff=rows)


@app.route("/robots.txt")
def robots():
    return Response("User-agent: *\nDisallow:\n", mimetype="text/plain")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5002)
