#!/bin/bash

if ! LC_ALL=C locale -a | grep -Fx 'en_CA.utf8' >/dev/null; then
  sudo /usr/bin/omarchy-locale-generate en-CA
fi

sudo localectl set-locale LANG=en_CA.UTF-8
