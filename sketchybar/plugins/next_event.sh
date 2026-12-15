#!/bin/bash

EVENT=$(icalBuddy -ea -n -b '' -li 1 -nc -eep '*' 'eventsToday' | cut -c 1-24)
DATETIME=$(icalBuddy -ea -n -b '' -li 1 -nc -iep 'datetime' 'eventsToday')
sketchybar --set "$NAME" label="$EVENT $DATETIME"
