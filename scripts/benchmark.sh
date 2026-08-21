#!/bin/bash

BASE_URL="http://127.0.0.1:8081"
ITERATIONS=100


echo "Target: $BASE_URL"
echo "Iterations: $ITERATIONS"
echo

benchmark() {
    NAME="$1"
    URL="$2"

    echo "Testing: $NAME"

    START=$(date +%s%N)

    for ((i=1; i<=ITERATIONS; i++)); do
        curl -s "$URL" > /dev/null
    done

    END=$(date +%s%N)

    ELAPSED_NS=$((END - START))
    ELAPSED_MS=$((ELAPSED_NS / 1000000))

    echo "Total: ${ELAPSED_MS} ms"

    if [ "$ELAPSED_MS" -gt 0 ]; then
        AVG=$(awk "BEGIN {printf \"%.2f\", $ELAPSED_MS / $ITERATIONS}")
        echo "Average: ${AVG} ms/request"
    fi

    echo
}

echo "--- Warm-cache benchmark ---"
echo

benchmark "Product 1" "$BASE_URL/products/1"
benchmark "Product 100" "$BASE_URL/products/100"
benchmark "Product list" "$BASE_URL/products"



redis-cli keys '*'