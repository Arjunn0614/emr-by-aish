#!/bin/bash

sudo pip3 install pandas numpy scikit-learn boto3 plotly pyarrow fastparquet

sudo mkdir -p /usr/local/lib/python3.8/site-packages/custom_modules
sudo chmod 755 /usr/local/lib/python3.8/site-packages/custom_modules

echo "Bootstrap action completed"