import os


class Config:
    MYSQL_HOST = os.getenv("MYSQL_HOST", "127.0.0.1")
    MYSQL_PORT = int(os.getenv("MYSQL_PORT", "3306"))
    MYSQL_USER = os.getenv("MYSQL_USER", "day5_app")
    MYSQL_PASSWORD = os.getenv("MYSQL_PASSWORD", "Day5App_2026!")
    MYSQL_DATABASE = os.getenv("MYSQL_DATABASE", "day5_catalog")

    REDIS_HOST = os.getenv("REDIS_HOST", "127.0.0.1")
    REDIS_PORT = int(os.getenv("REDIS_PORT", "6379"))
    REDIS_DB = int(os.getenv("REDIS_DB", "0"))

    CACHE_TTL = int(os.getenv("CACHE_TTL", "60"))