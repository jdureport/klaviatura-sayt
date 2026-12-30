#!/bin/bash
# Emulyatorda: örnatadi, launcher qiladi, asosiy imo-işoralarni sinaydi
P=uz.mavzugir.launcher; mkdir -p r; s(){ sleep ${2:-3}; adb exec-out screencap -p > r/$1.png; adb shell pidof $P >/dev/null || echo "ÖLDI: $1" >> r/natija.txt; }
f(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -qE "$2" && echo "ok $1" >> r/natija.txt || echo "YÖQ $1" >> r/natija.txt; }
adb logcat -c; adb install -r mavzugir.apk >> r/natija.txt 2>&1
adb shell am start -W -n $P/.MainActivity >> r/natija.txt; s 1-sozlama 5
adb shell cmd package set-home-activity $P/.BoshEkran >> r/natija.txt; adb shell input keyevent HOME; s 2-uy 8; f uy 'Batareya'
read W H < <(adb shell wm size | tail -1 | grep -oE '[0-9]+x[0-9]+' | tr x ' ')
sw(){ adb shell input swipe $((W*$1/100)) $((H*$2/100)) $((W*$3/100)) $((H*$4/100)) 250; }
sw 50 65 50 25; s 3-royxat; f royxat 'Qidiriş'
adb shell input keyevent BACK; sleep 1; f orqaga 'Batareya'
sw 80 60 80 90; s 4-panel; f panel 'Bluetooth'
adb shell input keyevent BACK; sleep 2; f panel_orqaga 'Batareya'
sw 20 60 20 90; s 5-bildirishnoma; adb shell cmd statusbar collapse; sleep 1
adb shell input swipe $((W/2)) $((H*70/100)) $((W/2)) $((H*70/100)) 1200; s 6-menyu; f menyu 'Vidjet qöşiş'; adb shell input keyevent BACK; sleep 1
sw 50 65 50 25; sleep 2; adb shell input tap $((W/2)) $((H*91/100)); sleep 2; adb shell input text sett; s 7-qidiruv; adb shell input keyevent BACK; adb shell input keyevent BACK; sleep 1
adb shell input keyevent HOME; sleep 2; sw 50 65 50 25; s 9-saqlangan; f saqlandi 'text="sett"'
adb shell am force-stop $P; adb shell input keyevent HOME; sleep 6; sw 50 65 50 25; s 10-qayta; f qayta_ishga 'text="sett"'
B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep 'Qidiruvni tozalaş' | grep -oE '\[[0-9]+,[0-9]+\]\[[0-9]+,[0-9]+\]' | grep -oE '[0-9]+' | tr '\n' ' '); set -- $B; echo "x: $B" >> r/natija.txt
adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); s 11-tozalangan; f tozalandi 'text="Qidiriş"|hint="Qidiriş"'; f eski_soz_yoq_bolsin 'text="sett"'
adb shell input keyevent BACK; adb shell input keyevent BACK; sleep 1
adb shell cmd uimode night yes; sleep 3; adb shell input keyevent HOME; s 8-tun 4
adb shell dumpsys package $P | grep -E "versionCode|targetSdk" >> r/natija.txt
adb logcat -d -b crash > r/crash.txt; adb logcat -d | grep -iE "Mavzugir|AndroidRuntime" | tail -60 > r/log.txt; cat r/natija.txt
