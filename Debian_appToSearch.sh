# 1. Install all necessary programs from Debian repositories
sudo apt update && sudo apt install -y zenity desktop-file-utils curl && \

# 2. Create all necessary folders in your home directory
mkdir -p ~/.local/bin ~/.local/share/applications ~/.local/share/icons && \

# 3. Write the complete, improved installation script
cat << 'EOF' > ~/.local/bin/appimage-installer.sh
#!/bin/bash
APP_NAME=$(zenity --entry --title="AppImage Installer" --text="Enter the name of the application:")
if [ -z "$APP_NAME" ]; then exit 1; fi

FILE_NAME=$(echo "$APP_NAME" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')

# Selects any file (even without .appimage extension)
APP_PATH=$(zenity --file-selection --title="Select application file (AppImage, binary, script)")
if [ -z "$APP_PATH" ]; then exit 1; fi
chmod +x "$APP_PATH"

# Prompt for a web domain to download an icon automatically
DOMAIN=$(zenity --entry --title="Online Icon" --text="Enter a domain to fetch an icon (e.g., discord.com).\nLeave empty for manual selection:")

ICON_PATH="$HOME/.local/share/icons/$FILE_NAME.png"

if [ -n "$DOMAIN" ]; then
    # Downloading 128x128 icon via Google Favicon API
    curl -s "https://www.google.com/s2/favicons?sz=128&domain=$DOMAIN" -o "$ICON_PATH"
    
    # If the download failed or returned an empty file, fallback to manual selection
    if [ ! -s "$ICON_PATH" ] || [ $(stat -c%s "$ICON_PATH") -le 1000 ]; then
        zenity --error --title="Download Error" --text="Could not fetch the icon. Switching to manual selection."
        DOMAIN=""
    fi
fi

if [ -z "$DOMAIN" ]; then
    ICON_PATH=$(zenity --file-selection --title="Select icon from disk" --file-filter="Images | *.png *.svg *.jpg")
    if [ -z "$ICON_PATH" ]; then 
        ICON_PATH="application-x-executable"
    fi
fi

DESKTOP_PATH="$HOME/.local/share/applications/$FILE_NAME.desktop"

cat << EOM > "$DESKTOP_PATH"
[Desktop Entry]
Type=Application
Name=$APP_NAME
Exec="$APP_PATH"
Icon=$ICON_PATH
Terminal=false
Categories=Utility;
EOM

update-desktop-database ~/.local/share/applications/
zenity --info --title="Done!" --text="Application '$APP_NAME' has been successfully added."
EOF

# 4. Make the script executable
chmod +x ~/.local/bin/appimage-installer.sh && \

# 5. Create the main launcher for GNOME search
cat << EOF > ~/.local/share/applications/appimage-installer.desktop
[Desktop Entry]
Type=Application
Name=AppImage Installer
Comment=Quickly add any application to GNOME
Exec=$HOME/.local/bin/appimage-installer.sh
Icon=system-software-install
Terminal=false
Categories=System;Setup;
EOF

# 6. Final update of the application database
update-desktop-database ~/.local/share/applications/