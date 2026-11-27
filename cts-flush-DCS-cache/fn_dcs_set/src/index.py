# Function to set keys in DCS cache for a specific namespace
# the function sets 100 keys with the pattern {DCS_NAMESPACE}:key-{i} and corresponding values {value-{i}}

from redis.backoff import ExponentialBackoff
from redis.retry import Retry
from redis.client import Redis
from redis.connection import BlockingConnectionPool
from redis.exceptions import BusyLoadingError, ConnectionError, TimeoutError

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
    

# function handler for setting keys in DCS cache for a specific namespace
def handler(event, context):
    logger = context.getLogger()
    output = {}

    DCS_NAMESPACE = context.getUserData("DCS_NAMESPACE")    

    try:
        with dcs_client.pipeline() as pipe:
            for i in range(0, 100):
                pipe.set(f"{DCS_NAMESPACE}:key-{i}", f"value-{i}")
            pipe.execute()
        
        logger.info(
            f"Successfully set all keys in DCS instance for namespace {DCS_NAMESPACE}"
        )
        output = {
            "status": "OK",
            "message": f"Successfully set keys in namespace {DCS_NAMESPACE}",
        }

    except ConnectionError as e:
        logger.error(f"Failed to connect to DCS instance: {e}")
        output = {
            "status": "ERROR",
            "message": f"Failed to connect to DCS instance: {e}",
        }

    return output
