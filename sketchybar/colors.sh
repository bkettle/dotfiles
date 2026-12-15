#!/usr/bin/env bash

### Sonokai
export BLACK=0xff181819
export WHITE=0xffe2e2e3
export RED=0xfffc5d7c
export GREEN=0xff9ed072
export BLUE=0xff76cce0
export YELLOW=0xffe7c664
export ORANGE=0xfff39660
export MAGENTA=0xffb39df3
export GREY=0xff7f8490
export TRANSPARENT=0x00000000
export BG0=0xff2c2e34
export BG1=0xff363944
export BG2=0xff414550
export THEME="DARK"


# General bar colors
export BAR_COLOR=$BG0
export BAR_BORDER_COLOR=$BG1
export BACKGROUND_1=$BG1
export BACKGROUND_2=$BG2
if [ $THEME = "LIGHT" ]; then
  export ICON_COLOR=$BLACK  # Color of all icons
  export LABEL_COLOR=$BLACK # Color of all labels
  export POPUP_BORDER_COLOR=$BLACK
  export SHADOW_COLOR=$BG1
else
  export ICON_COLOR=$WHITE  # Color of all icons
  export LABEL_COLOR=$WHITE # Color of all labels
  export POPUP_BORDER_COLOR=$WHITE
  export SHADOW_COLOR=$BG1
fi
export POPUP_BACKGROUND_COLOR=$BAR_COLOR
