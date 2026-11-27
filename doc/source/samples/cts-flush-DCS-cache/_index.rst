Sample to flush DCS cache on FunctionGraph deployment
=====================================================

.. toctree::
    :maxdepth: 1
    :hidden:


This sample demonstrates how to create a FunctionGraph function that flushes DCS 
cache based on code deployment action.

Prerequisites
-------------

Before running this example, ensure you have the following:

- :ref:`prerequisites`
- Configured DCS instance with the credentials and VPC and Subnet.
   
Overview
-------------

.. image:: ./overview.drawio.svg
  :width: 500
  :alt: Components


This sample consists of three FunctionGraph functions:

- one for flushing the DCS cache **fn-dcs-flush**,
- one for setting cache values **fn-dcs-set**,
- one for retrieving cache values **fn-dcs-get**.

All functions require the dependencies specified in the `fn_dependencies` directory.

Function fn-dcs-flush
""""""""""""""""""""""""""""""""""""""""""""""

The function **fn-dcs-flush** is triggered by CTS on **every** function code deployment action.

The flush of cache on specified Namespace is only executed if the triggering function is listed in the **FUNCTION_NAMES_TO_LISTEN** environment variable
and the function is in the Project specified by the **FUNCTION_PROJECT_ID** environment variable.

.. literalinclude:: ../../../../cts-flush-DCS-cache/fn_dcs_flush/src/index.py
  :language: python
  :caption: cts-flush-DCS-cache/fn_dcs_flush/src/index.py

.. list-table::
  :header-rows: 1

  * - Environment variable
    - Sample value
    - Description
  * - DCS_HOST
    - 
    - The DCS host address.
  * - DCS_PORT
    - 6379
    - The DCS port number.
  * - DCS_PASSWORD
    - 
    - The password for the DCS instance.
  * - DCS_NAMESPACE
    - fn_dcs
    - The namespace for the DCS instance.
  * - FUNCTION_NAMES_TO_LISTEN 
    - fn-dcs-set
    - The names of the functions triggering a cache flush.
  * - FUNCTION_PROJECT_ID
    - 
    - The ID of the project to which the function belongs.


Function fn-dcs-set
""""""""""""""""""""""""""""""""""""""""""""""

The function **fn-dcs-set** is used to set cache values in the specified DCS namespace.

.. literalinclude:: ../../../../cts-flush-DCS-cache/fn_dcs_set/src/index.py
  :language: python
  :caption: cts-flush-DCS-cache/fn_dcs_set/src/index.py

.. list-table::
  :header-rows: 1

  * - Environment variable
    - Sample value
    - Description
  * - DCS_HOST
    - 
    - The DCS host address.
  * - DCS_PORT
    - 6379
    - The DCS port number.
  * - DCS_PASSWORD
    - 
    - The password for the DCS instance.
  * - DCS_NAMESPACE
    - fn_dcs
    - The namespace for the DCS instance.



Function fn-dcs-get
""""""""""""""""""""""""""""""""""""""""""""""

The function **fn-dcs-get** is used to retrieve cache values from the specified DCS namespace.

.. literalinclude:: ../../../../cts-flush-DCS-cache/fn_dcs_get/src/index.py
  :language: python
  :caption: cts-flush-DCS-cache/fn_dcs_get/src/index.py

.. list-table::
  :header-rows: 1

  * - Environment variable
    - Sample value
    - Description
  * - DCS_HOST
    - 
    - The DCS host address.
  * - DCS_PORT
    - 6379
    - The DCS port number.
  * - DCS_PASSWORD
    - 
    - The password for the DCS instance.
  * - DCS_NAMESPACE
    - fn_dcs
    - The namespace for the DCS instance.

Function dependencies
""""""""""""""""""""""""""""""""""""""""""""""

The functions in this sample rely on the following Python packages:

- redis: The Redis client library for Python, used to interact with the DCS instance.

.. literalinclude:: ../../../../cts-flush-DCS-cache/fn_dependencies/requirements.txt
  :language: text
  :caption: cts-flush-DCS-cache/fn_dependencies/requirements.txt


Terraform files
--------------------------

Terraform config files
""""""""""""""""""""""""""""""""""""""""""""""

.. tabs::

    .. tab:: variables.tf

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/variables.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/variables.tf

    .. tab:: variables.tfvars

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/variables.tfvars
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/variables.tfvars

    .. tab:: variables.auto.tfvars

        Create and adapt this file with your own values:

       .. code-block:: hcl
          :caption: cts-flush-DCS-cache/terraform/variables.auto.tfvars

          DCS_HOST     = ""
          DCS_PORT     = "6379"
          DCS_PASSWORD = ""

          TEST_USER_NAME = ""
          TEST_USER_ID   = ""

          VPC_ID = ""
          NETWORK_ID = ""

          DCS_NAMESPACE ="fn_dcs"


FunctionGraph deployment files
""""""""""""""""""""""""""""""""""""""""""""""
.. tabs::

    .. tab:: Function fn-dcs-set

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dcs-set.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dcs-set.tf

    .. tab:: Function fn-dcs-get

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dcs-get.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dcs-get.tf

    .. tab:: Function fn-dcs-flush

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dcs-flush.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dcs-flush.tf
   
    .. tab:: Function dependencies

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dependencies.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dependencies.tf

    .. tab:: Function Agency

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-agency.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-agency.tf

    .. tab:: Function CTS-trigger

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dcs-flush-trigger-cts.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dcs-flush-trigger-cts.tf

    .. tab:: Function LogGroup

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-logging.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-logging.tf

    .. tab:: Function test events

      .. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/fn-dcs-flush-testevent-cts.tf
        :language: hcl
        :caption: cts-flush-DCS-cache/terraform/fn-dcs-flush-testevent-cts.tf


Variables
""""""""""""""""""""""""""""""""""""""""""""""

Sample variables file:

.. literalinclude:: ../../../../cts-flush-DCS-cache/terraform/variables.tfvars
  :language: hcl
  :caption: cts-flush-DCS-cache/terraform/variables.tfvars


You might want to adjust the variables to your need.

Makefile
""""""""""""""""""""""""""""""""""""""""""""""

Sample Makefile:

.. literalinclude:: ../../../../cts-flush-DCS-cache/Makefile
  :language: make
  :caption: cts-flush-DCS-cache/Makefile

You might want to adjust the following variables to your need:

.. code-block:: make

    # Terraform backend configuration
    BACKEND_CONFIG_BUCKET := "doc-samples-tf-backend"
    BACKEND_CONFIG_KEY := "terraform_state/python/custom-rule-cts-flush-DCS-cache.tf"
    BACKEND_CONFIG_REGION := "eu-de"
    BACKEND_CONFIG_ENDPOINTS := "endpoints={s3=\"https://obs.eu-de.otc.t-systems.com\"}"


Deploy
--------------

To deploy using Terraform run:

.. code-block:: bash

    make tf_apply

To destroy the deployed resources using Terraform run:

.. code-block:: bash

    make tf_destroy

Test
----

Test deployed resources
""""""""""""""""""""""""""""""""""""""""""""""

The following commands allow you to interact with the deployed DCS cache functions.
To test the deployed resources the Makefile provides the following targets:

To set values in the cache, run:
.. code-block:: bash

    make test_set

To get values from the cache, run:

.. code-block:: bash

    make test_get

To flush the cache, run:

.. code-block:: bash

    make test_flush

Test CTS trigger behavior
""""""""""""""""""""""""""""""""""""""""""""""

1. Write data to the cache using fn-dcs-set:
    .. code-block:: bash

        make test_set

2. Check data in DCS using fn-dcs-get:

    .. code-block:: bash

        make test_get

3. Apply changes to source code of fn-dcs-set and redeploy:

    .. code-block:: bash

        make tf_apply

  As soon as the changes to fn-dcs-set are applied and redeployed, the data in DCS will be deleted.      

4. Check data in DCS using fn-dcs-get again:

    .. code-block:: bash

        make test_get
  