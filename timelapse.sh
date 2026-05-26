#!/bin/bash

# ==========================================
# Configuration
# ==========================================
INTERVAL=60             # Time between pictures in seconds (60 = 1 minute, 3600 = 1 hour)
OUT_DIR="./timelapse"   # Directory to save images
DEVICES=("/dev/video0" "/dev/video1" "/dev/video2") # List of cameras to use
RESOLUTION="1920x1080"  # Resolution (fswebcam usually downscales if a camera doesn't support 1080p)

# Create output directories for each camera
for DEV in "${DEVICES[@]}"; do
    CAM_NAME=$(basename "$DEV")
    mkdir -p "$OUT_DIR/$CAM_NAME"
done

echo "Starting timelapse on cameras: ${DEVICES[*]}. Pictures every $INTERVAL seconds."
echo "Saving to $OUT_DIR. Press Ctrl+C to stop."

while true; do
    # Generate timestamp for the filename
    TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    
    for DEV in "${DEVICES[@]}"; do
        CAM_NAME=$(basename "$DEV")
        FILENAME="$OUT_DIR/$CAM_NAME/img_$TIMESTAMP.jpg"
        
        # -d: device, -r: resolution, --no-banner: hides timestamp banner, 
        # -S 20: skips first 20 frames so auto-exposure/focus can adjust
        fswebcam -d "$DEV" -r "$RESOLUTION" --no-banner -S 20 "$FILENAME" > /dev/null 2>&1 &
    done
    
    wait # Wait for all background captures to finish
    
    echo "Captured pictures. Sleeping for $INTERVAL seconds..."
    sleep "$INTERVAL"
done
