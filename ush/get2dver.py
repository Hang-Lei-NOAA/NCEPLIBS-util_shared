#!/usr/bin/env python3
 
# Given the model name or NET, returns the 2 digit version number defined on ECFLOW suite level. The following should be defined in the env :  $envir, ECF_HOST and ECF_PORT 
# Usage python get2dver.py hrrr
# Input : model name or NET
# Output : 2digit version number in format of  v??.??

#Arash Bigdeli Oct 2022

import os, re, sys
import ecflow
import argparse

parser = argparse.ArgumentParser(description='Given the model name. returns a 2digit version number defined on suite level')
parser.add_argument('model', metavar='model', type=str, help='model name to search in ecflow')
args = parser.parse_args()

NET=args.model+"_ver"

envir = os.getenv("envir")
ECF_PORT = os.getenv("ECF_PORT")
ECF_HOST = os.getenv("ECF_HOST")

assert envir in ["prod","para","test"], f"ERROR: $envir ({envir}) is not defined to an acceptable value. Quitting..."

if envir in ["prod"]: expectedecfport="31415"
elif envir in ["para","test"]: expectedecfport="14142"
assert ECF_PORT == expectedecfport, f"ECF_PORT {ECF_PORT} is not consistent with this environment ({envir})! Quitting..."


ci = ecflow.Client()
ci.sync_local()
defs = ci.get_defs()
suite = defs.find_suite(envir)

assert hasattr(suite,'find_variable'), f"Make sure HOST={ECF_HOST} is active, suite was empty ! Quitting ..."

lenout=len(str(suite.find_variable(NET)).replace('\'','').split())
assert lenout != 1, f"The variable {NET} was not found in HOST={ECF_HOST} envir={envir} ! Quitting..."
ver='.'.join(str(suite.find_variable(NET)).replace('\'','').split()[2].split('.')[:2])

print(f"{ver}")
