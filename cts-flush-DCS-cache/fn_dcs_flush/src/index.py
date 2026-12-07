# Function to flush DCS cache for a specific namespace.
# The function is triggered by a CTS event indicating an update to the function code
# It listens for updates to specific functions and flushes the corresponding DCS namespace cache.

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


# function handler for processing CTS events and flushing DCS cache
def handler(event, context):
    logger = context.getLogger()
    output = {}

    logger.info(f"Received event: {event}")

    DCS_NAMESPACE = context.getUserData("DCS_NAMESPACE")

    # Get the project ID of the function to listen for
    # This is used to filter CTS events for the specific project
    FUNCTION_PROJECT_ID = context.getUserData("FUNCTION_PROJECT_ID")

    # Get the list of function names to listen for
    # This is used to filter CTS events for the specific functions
    FUNCTION_NAMES_TO_LISTEN = context.getUserData("FUNCTION_NAMES_TO_LISTEN")

    # Extract the CTS message from the event
    ctsmsg = event["cts"]

    # trace_name indicates the action performed on the function
    CTS_ACTION = ctsmsg["trace_name"]

    # check if the action is updateFunctionCode
    if CTS_ACTION != "updateFunctionCode":
        return {
            "status": "WARNING",
            "message": f"Invalid action - {CTS_ACTION}",
        }

    # resource_name is the name of the function being updated
    CTS_FUNCTION_NAME = ctsmsg["resource_name"]

    # resource_id is the project ID of the function being updated
    CTS_FUNCTION_PROJECT_ID = ctsmsg["resource_id"]

    # Check if the function project ID matches the expected project ID
    if CTS_FUNCTION_PROJECT_ID != FUNCTION_PROJECT_ID:
        return {
            "status": "WARNING",
            "message": f"Function project ID mismatch - {CTS_FUNCTION_PROJECT_ID} != {FUNCTION_PROJECT_ID}",
        }

    # Check if the function name is in the list of functions to listen for
    for fn in FUNCTION_NAMES_TO_LISTEN.split(","):
        if fn.strip().lower() == CTS_FUNCTION_NAME.lower():
            break
    else:
        return {
            "status": "WARNING",
            "message": f"Function {CTS_FUNCTION_NAME} is not in the list to listen",
        }

    try:
        cursor = 0
        pattern = f"{DCS_NAMESPACE}:*"
        batch_size = 100

        while True:
            cursor, keys = dcs_client.scan(
                cursor=cursor, match=pattern, count=batch_size
            )
            if keys:
                dcs_client.delete(*keys)

            if cursor == 0:
                break

        logger.info(f"Successfully flushed DCS for namespace {DCS_NAMESPACE}")

        output = {
            "status": "OK",
            "message": f"Successfully flushed DCS  for namespace {DCS_NAMESPACE}",
        }
    except ConnectionError as e:
        logger.error(f"Failed to flush DCS: {e}")
        output = {
            "status": "ERROR",
            "message": f"Failed to flush DCS: {e}",
        }

    return output
