#!/bin/sh

rm server.log
socat -v TCP-LISTEN:8001,reuseaddr,fork "EXEC:awk -f controller.awk"
