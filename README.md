# Traitement de flux vidéos : Évaluation 

## Introduction
Nous avons procédé de manière progressive, en commençant par un pipeline simple que nous avons testé et validé. Par la suite, nous avons ajouté, étape par étape, de nouvelles fonctionnalités afin d’obtenir un pipeline correspondant à la consigne initiale.

## 1. Premier Pipeline - Capture, traitement, streaming et enregistrement

Le premier pipeline sert à capturer ce qui est affiché à l'écran, redimensionner l'image, incruster un chronomètre au centre en haut de l'écran, et ensuite streamer ce flux en Motion JPEG et l'enregistrer au format .avi. 

### Commandes GStreamer pour le premier pipeline :

1. **Capture de l'écran avec une fréquence de 5 Hz** :
   ```bash
   gst-launch-1.0 dx9screencapsrc x=100 y=100 ! video/x-raw,framerate=5/1 ! videoconvert ! dshowvideosink
    ```
2. **Redimensionnement à 800x600** :
    ```bash
    gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ! video/x-raw,framerate=5/1 ! videoconvert ! dshowvideosink
    ```

3. **Incrustation du chronometre** :
    ```bash
    gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ! video/x-raw,framerate=5/1 ! videoconvert ! timeoverlay halignment=center ! dshowvideosink
    ```

4. **Streaming du flux** :
    ```bash
    gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ^
    ! video/x-raw,framerate=5/1 ^
    ! videoconvert ^
    ! timeoverlay halignment=center ^
    ! videoscale ^
    ! avenc_h263 ^
    ! rtph263ppay pt=96 ^
    ! udpsink host=127.0.0.1 port=5000
    ```

5. **Streaming du flux en flux Motion JPEG** :
    ```bash
    gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ^
    ! videoconvert ^
    ! timeoverlay halignment=center ^
    ! video/x-raw,format=I420,width=800,height=600,framerate=5/1 ^
    ! jpegenc quality=85 ^
    ! rtpjpegpay name=pay0 ^
    ! udpsink host=127.0.0.1 port=5000
    ```

6. **Enregistrement du flux en AVI et streaming** :
    ```bash
    gst-launch-1.0 dx9screencapsrc x=100 y=100 width=800 height=600 ^
    ! videoconvert ^
    ! timeoverlay halignment=center ^
    ! video/x-raw,format=I420,width=800,height=600,framerate=5/1 ^
    ! tee name=t ^
    t. ! queue ! jpegenc quality=85 ! rtpjpegpay ! udpsink host=127.0.0.1 port=5000 ^
    t. ! queue ! jpegenc quality=85 ! avimux ! filesink location="capture.avi"
    ```

## 2. Deuxième Pipeline - Réception et affichage du flux en streaming

Le deuxième pipeline permet de recevoir le flux vidéo diffusé via UDP sur le port 5000 et de l'afficher. Ce flux est décompressé (JPEG) et l'affiche sur l'écran.

    ```bash
    gst-launch-1.0 ^
    udpsrc port=5000 caps="application/x-rtp, media=(string)video, encoding-name=(string)JPEG" ^
    ! rtpjpegdepay ^
    ! jpegdec ^
    ! autovideosink
    ```

## 3. Troisième Pipeline - Lecture du fichier AVI enregistré

Le troisième pipeline permet de lire le fichier vidéo .avi enregistré précédemment et de l'afficher à l'aide de GStreamer. Ce pipeline décode le fichier .avi et l'affiche sur l'écran.

    ```bash
    gst-launch-1.0 filesrc location="capture.avi" ^
    ! avidemux name=demux ^
    demux.video_0 ! decodebin ! autovideosink
    ```

## Application Mise en œuvre du premier pipeline

L'exercice d'application implémente le premier pipeline un exécutable Windows en ligne de commande, nommé finalWiemClotilde.cmd

### Diagramme du Pipeline

![Diagramme du pipeline](graphviz.png)



