#!/bin/bash
tcpdump -i any -X -vv 'tcp portrange 5000-5005' | tee logs.txt