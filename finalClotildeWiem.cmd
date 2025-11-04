@echo off

rem Définir le répertoire où le fichier .dot sera généré
set GST_DEBUG_DUMP_DOT_DIR=.

rem Définir le niveau de debug pour générer le fichier .dot
set GST_DEBUG=2

gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ^
! videoconvert ^
! timeoverlay halignment=center ^
! video/x-raw,format=I420,width=800,height=600,framerate=5/1 ^
! tee name=t ^
t. ! queue ! jpegenc quality=85 ! rtpjpegpay ! udpsink host=127.0.0.1 port=5000 ^
t. ! queue ! jpegenc quality=85 ! avimux ! filesink location="clotildewiem.avi"
