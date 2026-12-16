from flask import Flask
import os
from config import DATABASE_URL
from .extensions import db

def create_app(test_config=None):
    app=Flask(__name__,static_folder="static",static_url_path="")
    app.config.update(SQLALCHEMY_DATABASE_URI=DATABASE_URL,SQLALCHEMY_TRACK_MODIFICATIONS=False,SQLALCHEMY_ENGINE_OPTIONS={"pool_pre_ping":True},SECRET_KEY=os.getenv("SECRET_KEY","local-voucher-demo-change-me"))
    if test_config:app.config.update(test_config)
    db.init_app(app)
    from .modules.voucher.routes import bp
    app.register_blueprint(bp)
    @app.get("/")
    def index():return app.send_static_file("index.html")
    # Không CREATE TABLE, DROP hoặc seed khi khởi động.
    return app
