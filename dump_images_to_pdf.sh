#!/bin/bash

# Script to collate images from a folder into a single PDF
# Usage: ./images_to_pdf.sh -d <directory> -p <prefix>

set -e

# Default values
DIR=""
PREFIX="collated"

# Function to display usage
usage() {
    echo "Usage: $0 -d <directory> -p <prefix>"
    echo "  -d: Directory containing images (required)"
    echo "  -p: Prefix for output PDF filename (default: 'collated')"
    echo "  -h: Display this help message"
    exit 1
}

# Parse command line arguments
while getopts "d:p:h" opt; do
    case $opt in
        d) DIR="$OPTARG" ;;
        p) PREFIX="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done

# Check if directory was provided
if [ -z "$DIR" ]; then
    echo "Error: Directory path is required"
    usage
fi

# Check if directory exists
if [ ! -d "$DIR" ]; then
    echo "Error: Directory '$DIR' does not exist"
    exit 1
fi

# Define supported image extensions
EXTENSIONS=("png" "jpg" "jpeg" "avif" "avi" "webp" "gif" "bmp" "tiff" "tif" "PNG" "JPG" "JPEG" "WEBP" "GIF" "BMP" "TIFF" "TIF")

# Create temporary file to store list of images
TEMP_LIST=$(mktemp)

#First make sure there are no whitespaces in filenames
find "$DIR" -maxdepth 2 -type f -name "* *" -exec bash -c 'mv "$0" "${0// /_}"' {} \;

# Find all images and sort them alphabetically
for ext in "${EXTENSIONS[@]}"; do
    find "$DIR" -maxdepth 2 -type f -name "*.$ext" >> "$TEMP_LIST" 2>/dev/null || true
done

# Sort the list alphabetically by filename
sort "$TEMP_LIST" -o "$TEMP_LIST"

# Count images found
IMAGE_COUNT=$(wc -l < "$TEMP_LIST" | tr -d ' ')

if [ "$IMAGE_COUNT" -eq 0 ]; then
    echo "No images found in directory: $DIR"
    rm "$TEMP_LIST"
    exit 1
fi

echo "Found $IMAGE_COUNT image(s) in $DIR"

# Generate output filename with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
OUTPUT_PDF="${PREFIX}_${TIMESTAMP}.pdf"

echo "Creating PDF: $OUTPUT_PDF"
echo "Processing images alphabetically..."

# Convert images to PDF using ImageMagick
# Using -density 300 and -quality 100 to preserve resolution
magick -density 300 -quality 100 $(cat "$TEMP_LIST") "$OUTPUT_PDF"

# Clean up
rm "$TEMP_LIST"

if [ -f "$OUTPUT_PDF" ]; then
    echo "Success! PDF created: $OUTPUT_PDF"
    echo "File size: $(du -h "$OUTPUT_PDF" | cut -f1)"
else
    echo "Error: Failed to create PDF"
    exit 1
fi
