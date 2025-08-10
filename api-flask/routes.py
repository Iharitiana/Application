from flask import Blueprint, request, jsonify, current_app, send_from_directory
from flask_mysqldb import MySQL
import jwt
import datetime
import os
from models import hash_password, verify_password

bp = Blueprint('api', __name__)
mysql = MySQL()

def token_required(f):
    def decorator(*args, **kwargs):
        token = None
        if 'Authorization' in request.headers:
            token = request.headers['Authorization'].split(" ")[1]
        if not token:
            return jsonify({'message': 'Token manquant'}), 401
        try:
            data = jwt.decode(token, current_app.config['SECRET_KEY'], algorithms=["HS256"])
            current_user = data
        except:
            return jsonify({'message': 'Token invalide'}), 401
        return f(current_user, *args, **kwargs)
    decorator.__name__ = f.__name__
    return decorator

@bp.route('/register', methods=['POST'])
def register():
    data = request.form
    nom = data.get('nom')
    prenom = data.get('prenom')
    email = data.get('email')
    password = data.get('password')
    type = data.get('type')
    if not all([nom, prenom, email, password, type]):
        return jsonify({'success': False, 'message': 'Champs manquants'})
    cur = mysql.connection.cursor()
    cur.execute("SELECT id FROM users WHERE email=%s", (email,))
    if cur.fetchone():
        return jsonify({'success': False, 'message': 'Email déjà utilisé'})
    hashed = hash_password(password)
    cur.execute("INSERT INTO users (nom, prenom, email, password, type) VALUES (%s, %s, %s, %s, %s)",
                (nom, prenom, email, hashed, type))
    mysql.connection.commit()
    return jsonify({'success': True})

@bp.route('/login', methods=['POST'])
def login():
    data = request.form
    email = data.get('email')
    password = data.get('password')
    cur = mysql.connection.cursor()
    cur.execute("SELECT id, nom, prenom, password, type FROM users WHERE email=%s", (email,))
    user = cur.fetchone()
    if not user or not verify_password(password, user[3]):
        return jsonify({'success': False})
    token = jwt.encode({
        'id': user[0],
        'nom': user[1],
        'prenom': user[2],
        'type': user[4],
        'exp': datetime.datetime.utcnow() + datetime.timedelta(hours=24)
    }, current_app.config['SECRET_KEY'], algorithm="HS256")
    return jsonify({'success': True, 'token': token, 'type': user[4]})

@bp.route('/posts', methods=['GET'])
@token_required
def get_posts(current_user):
    cur = mysql.connection.cursor()
    cur.execute("""
        SELECT p.id, p.text, p.date, u.nom, u.prenom
        FROM posts p JOIN users u ON p.admin_id = u.id
        ORDER BY p.date DESC
    """)
    posts = []
    for row in cur.fetchall():
        post_id, text, date, nom, prenom = row
        cur.execute("SELECT image_path FROM images WHERE post_id=%s", (post_id,))
        images = [request.host_url + 'uploads/' + img[0] for img in cur.fetchall()]
        posts.append({
            'id': post_id,
            'text': text,
            'date': date.strftime('%d/%m/%Y %H:%M'),
            'admin_name': f"{nom} {prenom}",
            'images': images
        })
    return jsonify({'posts': posts})

@bp.route('/posts', methods=['POST'])
@token_required
def add_post(current_user):
    if current_user['type'] != 'admin':
        return jsonify({'success': False, 'message': 'Non autorisé'}), 403
    text = request.form.get('text')
    files = request.files.getlist('images')
    if not text:
        return jsonify({'success': False, 'message': 'Texte requis'})
    cur = mysql.connection.cursor()
    cur.execute("INSERT INTO posts (text, admin_id, date) VALUES (%s, %s, NOW())", (text, current_user['id']))
    post_id = cur.lastrowid
    image_paths = []
    for file in files:
        filename = f"{post_id}_{file.filename}"
        path = os.path.join(current_app.config['UPLOAD_FOLDER'], filename)
        file.save(path)
        cur.execute("INSERT INTO images (post_id, image_path) VALUES (%s, %s)", (post_id, filename))
        image_paths.append(filename)
    mysql.connection.commit()
    return jsonify({'success': True, 'images': image_paths})

@bp.route('/uploads/<filename>')
def uploaded_file(filename):
    return send_from_directory(current_app.config['UPLOAD_FOLDER'], filename)

@bp.route('/posts/<int:post_id>', methods=['DELETE'])
@token_required
def delete_post(current_user, post_id):
    if current_user['type'] != 'admin':
        return jsonify({'success': False, 'message': 'Non autorisé'}), 403
    cur = mysql.connection.cursor()
    cur.execute("DELETE FROM images WHERE post_id=%s", (post_id,))
    cur.execute("DELETE FROM posts WHERE id=%s", (post_id,))
    mysql.connection.commit()
    return jsonify({'success': True})

@bp.route('/posts/<int:post_id>', methods=['PATCH'])
@token_required
def update_post(current_user, post_id):
    if current_user['type'] != 'admin':
        return jsonify({'success': False, 'message': 'Non autorisé'}), 403
    text = request.form.get('text')
    if not text:
        return jsonify({'success': False, 'message': 'Texte requis'})
    cur = mysql.connection.cursor()
    cur.execute("UPDATE posts SET text=%s WHERE id=%s", (text, post_id))
    mysql.connection.commit()
    return jsonify({'success': True})
