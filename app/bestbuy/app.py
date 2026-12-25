import os
import psycopg2
import psycopg2.extras
from flask import (
    Flask, request, session, redirect, url_for,
    render_template, render_template_string, abort, Response
)
import bcrypt

ADMIN_PATH = os.environ.get("ADMIN_PATH", "store-console-73fa")
SECRET_KEY = os.environ.get("SECRET_KEY", "dogville-secret-key-2024")

DB = dict(
    host=os.environ.get("DB_HOST", "db"),
    dbname=os.environ.get("DB_NAME", "dogville"),
    user=os.environ.get("DB_USER", "dogville"),
    password=os.environ.get("DB_PASSWORD", "dogville_db_pass"),
)

app = Flask(__name__)
app.secret_key = SECRET_KEY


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
    products = query("SELECT id, name, price, description FROM products ORDER BY id")
    return render_template("products.html", products=products)


@app.route("/product/<int:pid>")
def product(pid):
    p = query("SELECT id, name, price, description FROM products WHERE id=%s", (pid,), one=True)
    if not p:
        abort(404)
    return render_template("product.html", product=p)


@app.route("/api/products")
def api_products():
    products = query("SELECT id, name, price, description FROM products ORDER BY id")
    return {"products": [dict(r) for r in products]}


@app.route("/api/products/<int:pid>")
def api_product(pid):
    p = query("SELECT id, name, price, description FROM products WHERE id=%s", (pid,), one=True)
    if not p:
        abort(404)
    return dict(p)


@app.route("/robots.txt")
def robots():
    return Response(
        "User-agent: *\nDisallow: /%s\n" % ADMIN_PATH,
        mimetype="text/plain",
    )


@app.route("/" + ADMIN_PATH, methods=["GET", "POST"])
def admin_login():
    error = None
    if request.method == "POST":
        username = request.form.get("username", "")
        password = request.form.get("password", "")
        user = query("SELECT * FROM users WHERE username=%s AND is_admin=TRUE",
                     (username,), one=True)
        if user and bcrypt.checkpw(password.encode(), user["password_hash"].encode()):
            session["admin"] = user["id"]
            return redirect(url_for("admin_dashboard"))
        error = "Credenciais inválidas."
    return render_template("login.html", error=error)


def current_admin():
    uid = session.get("admin")
    if not uid:
        return None
    return query("SELECT * FROM users WHERE id=%s AND is_admin=TRUE", (uid,), one=True)


@app.route("/" + ADMIN_PATH + "/dashboard")
def admin_dashboard():
    user = current_admin()
    if not user:
        return redirect(url_for("admin_login"))
    # Renderiza a bio do perfil como template (funcionalidade de "bio formatada").
    rendered_bio = render_template_string(user["bio"] or "")
    return render_template("dashboard.html", user=user, rendered_bio=rendered_bio,
                           admin_path=ADMIN_PATH)


@app.route("/" + ADMIN_PATH + "/profile", methods=["GET", "POST"])
def admin_profile():
    user = current_admin()
    if not user:
        return redirect(url_for("admin_login"))
    if request.method == "POST":
        display_name = request.form.get("display_name", "")
        bio = request.form.get("bio", "")
        execute("UPDATE users SET display_name=%s, bio=%s WHERE id=%s",
                (display_name, bio, user["id"]))
        return redirect(url_for("admin_dashboard"))
    return render_template("profile.html", user=user, admin_path=ADMIN_PATH)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001)
