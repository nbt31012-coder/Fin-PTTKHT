import os
from dotenv import load_dotenv
from sqlalchemy.engine import URL
load_dotenv()
DATABASE_URL = URL.create("mysql+pymysql", username=os.getenv("DB_USER","root"),
                          password=os.getenv("DB_PASSWORD",""), host=os.getenv("DB_HOST","127.0.0.1"),
                          port=int(os.getenv("DB_PORT","3306")), database=os.getenv("DB_NAME","httt_ql_uu_dai_demo"),
                          query={"charset":"utf8mb4"})
