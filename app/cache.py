import redis

from app.config import Config


redis_client = redis.Redis(
    host=Config.REDIS_HOST,
    port=Config.REDIS_PORT,
    db=Config.REDIS_DB,
    decode_responses=True,
)


def get_cache(key):
    return redis_client.get(key)


def set_cache(key, value, ttl=None):
    redis_client.set(
        key,
        value,
        ex=ttl or Config.CACHE_TTL,
    )


def delete_cache(key):
    redis_client.delete(key)