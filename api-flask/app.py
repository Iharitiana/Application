from flask import Flask
from flask_cors import CORS
from flask_mysqldb import MySQL
from config import Config
from routes import bp
import os
app = Flask(__name__)
app.config.from_object(Config)
CORS(app)
mysql = MySQL(app)
app.register_blueprint(bp)

if not os.path.exists(app.config['UPLOAD_FOLDER']):
    os.makedirs(app.config['UPLOAD_FOLDER'])

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)