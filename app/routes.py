import json

from flask import Blueprint, jsonify, request

from app.cache import delete_cache, get_cache, set_cache
from app.db import get_connection


api = Blueprint("api", __name__)


@api.get("/health")
def health():
    return jsonify({
        "status": "healthy",
        "service": "day5-database-api",
    })


@api.get("/products")
def get_products():
    limit = request.args.get("limit", default=10, type=int)

    if limit < 1 or limit > 100:
        return jsonify({
            "error": "limit must be between 1 and 100"
        }), 400

    cache_key = f"products:limit:{limit}"

    cached = get_cache(cache_key)

    if cached:
        return jsonify({
            "source": "redis",
            "products": json.loads(cached),
        })

    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT
                    p.id,
                    p.sku,
                    p.name,
                    p.description,
                    p.price,
                    p.stock,
                    c.name AS category
                FROM products p
                JOIN categories c
                    ON p.category_id = c.id
                ORDER BY p.id
                LIMIT %s
                """,
                (limit,),
            )

            products = cursor.fetchall()

    finally:
        connection.close()

    set_cache(
        cache_key,
        json.dumps(products, default=str),
    )

    return jsonify({
        "source": "mysql",
        "products": products,
    })


@api.get("/products/<int:product_id>")
def get_product(product_id):
    cache_key = f"product:{product_id}"

    cached = get_cache(cache_key)

    if cached:
        return jsonify({
            "source": "redis",
            "product": json.loads(cached),
        })

    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT
                    p.id,
                    p.sku,
                    p.name,
                    p.description,
                    p.price,
                    p.stock,
                    c.name AS category
                FROM products p
                JOIN categories c
                    ON p.category_id = c.id
                WHERE p.id = %s
                """,
                (product_id,),
            )

            product = cursor.fetchone()

    finally:
        connection.close()

    if product is None:
        return jsonify({
            "error": "Product not found"
        }), 404

    set_cache(
        cache_key,
        json.dumps(product, default=str),
    )

    return jsonify({
        "source": "mysql",
        "product": product,
    })


@api.delete("/cache/products")
def clear_product_cache():
    for limit in range(1, 101):
        delete_cache(f"products:limit:{limit}")

    return jsonify({
        "message": "Product list cache cleared"
    })