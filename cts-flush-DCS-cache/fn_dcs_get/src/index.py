# Function to get key/value pairs from DCS cache for a specific namespace
# the function retrieves all keys matching the specified namespace pattern

from redis.backoff import ExponentialBackoff
from redis.client import Redis
from redis.connection import BlockingConnectionPool
from redis.exceptions import BusyLoadingError, ConnectionError, TimeoutError
from redis.retry import Retry

dcs_client = None

def create_dcs_client(context):
    # Get DCS connection details from user data
    DCS_HOST = context.getUserData("DCS_HOST")
    DCS_PORT = context.getUserData("DCS_PORT")
    DCS_PASSWORD = context.getUserData("DCS_PASSWORD")

    retry = Retry(ExponentialBackoff(), 3)
    pool = BlockingConnectionPool(
        host=DCS_HOST,
        port=DCS_PORT,
        password=DCS_PASSWORD,
        max_connections=20,
        timeout=3,
        socket_timeout=2,
        socket_connect_timeout=2,
        retry=retry,
        retry_on_error=[BusyLoadingError, ConnectionError, TimeoutError],
        health_check_interval=60,
        decode_responses=True,
    )
    return Redis(connection_pool=pool)

# function initializer for setting up the DCS client connection
def initializer(context):
    global dcs_client
    dcs_client = create_dcs_client(context)
    dcs_client.ping()


# function handler for retrieving key/value pairs from DCS cache for a specific namespace
def handler(event, context):
    logger = context.getLogger()
    output = {}
    
    DCS_NAMESPACE = context.getUserData("DCS_NAMESPACE")

    try:
        retrieved_items = []
        cursor = 0
        pattern = f"{DCS_NAMESPACE}:*"
        batch_size = 100

        while True:
            cursor, keys = dcs_client.scan(
                cursor=cursor, match=pattern, count=batch_size
            )
            for key in keys:
                value = dcs_client.get(key)
                retrieved_items.append({"key": key, "value": value})

            if cursor == 0:
                break

        logger.info(
            f"Successfully retrieved keys from DCS instance for namespace {DCS_NAMESPACE}"
        )
        output = {
            "status": "OK",
            "message": f"Successfully retrieved keys from DCS instance for namespace {DCS_NAMESPACE}",
            "keys": retrieved_items,
        }

    except ConnectionError as e:
        logger.error(f"Failed to connect to DCS instance: {e}")
        output = {
            "status": "ERROR",
            "message": f"Failed to connect to DCS instance: {e}",
        }

    return output
