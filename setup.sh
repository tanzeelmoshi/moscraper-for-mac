#!/bin/bash

# Ensure Homebrew Python distutils is present (macOS)
echo "[INFO] Checking for distutils..."
python3 -c 'import distutils' 2>/dev/null
if [ $? -ne 0 ]; then
  echo "[WARNING] distutils not found. Attempting to fix (macOS/Homebrew only)..."
  if command -v brew >/dev/null 2>&1; then
    echo "[INFO] Reinstalling python via Homebrew..."
    brew reinstall python
    echo "[INFO] Upgrading pip, setuptools, wheel..."
    python3 -m pip install --upgrade pip setuptools wheel
  else
    echo "[ERROR] Homebrew not found. Please install distutils manually for your Python."
    exit 1
  fi
else
  echo "[INFO] distutils is present."
fi

echo "[INFO] Upgrading pip, setuptools, wheel..."
pip install --upgrade pip setuptools wheel

echo "[INFO] Installing requirements..."
pip install -r requirements.txt

echo "[INFO] Installing undetected-chromedriver (if not present)..."
pip install undetected-chromedriver

echo "[INFO] Optimizing Chrome for faster startup..."
# Make optimization script executable
chmod +x optimize_chrome.sh 2>/dev/null || echo "[WARNING] Could not make optimize_chrome.sh executable"

echo "[INFO] Setup complete!"

# Performance tip
echo ""
echo "💡 Performance Tip: For faster Chrome startup, run './optimize_chrome.sh' before using the app."
echo ""

# Present user with options
echo ""
echo "🎯 MoScraper Setup Complete! Choose your preferred method:"
echo ""
echo "1. 🌐 Streamlit Web App (Original Python version)"
echo "2. 🧩 Chrome Extension (New! No login automation needed)"
echo "3. 🚀 Optimize Chrome Performance (Recommended before first use)"
echo ""
read -p "Enter your choice (1, 2, or 3): " choice

case $choice in
  1)
    echo ""
    echo "[INFO] Launching Streamlit LinkedIn Scraper app..."
    if [ -f "app.py" ]; then
      streamlit run app.py
      echo "[INFO] If the browser does not open automatically, visit http://localhost:8501 in your browser."
    else
      echo "[ERROR] app.py not found in the current directory. Please make sure you are in the project folder."
      exit 1
    fi
    ;;
  2)
    echo ""
    echo "🧩 Chrome Extension Setup Instructions:"
    echo ""
    echo "1. First, create extension icons from your logo:"
    cd chrome-extension/icons
    if command -v convert >/dev/null 2>&1; then
      echo "   [INFO] Creating icons using ImageMagick..."
      convert ../../logo2.png -resize 16x16 icon16.png 2>/dev/null || echo "   [WARNING] Could not create icon16.png"
      convert ../../logo2.png -resize 32x32 icon32.png 2>/dev/null || echo "   [WARNING] Could not create icon32.png"
      convert ../../logo2.png -resize 48x48 icon48.png 2>/dev/null || echo "   [WARNING] Could not create icon48.png"
      convert ../../logo2.png -resize 128x128 icon128.png 2>/dev/null || echo "   [WARNING] Could not create icon128.png"
      echo "   ✅ Icons created successfully!"
    else
      echo "   [INFO] ImageMagick not found. Please create these icons manually:"
      echo "      - icon16.png (16x16 pixels)"
      echo "      - icon32.png (32x32 pixels)" 
      echo "      - icon48.png (48x48 pixels)"
      echo "      - icon128.png (128x128 pixels)"
      echo "   You can use online tools like favicon.io to resize your logo."
    fi
    cd ../..
    
    echo ""
    echo "2. Install the Chrome Extension:"
    echo "   • Open Chrome and go to chrome://extensions/"
    echo "   • Enable 'Developer mode' (toggle in top-right)"
    echo "   • Click 'Load unpacked'"
    echo "   • Select the 'chrome-extension' folder in this directory"
    echo "   • The MoScraper extension will appear in your browser toolbar"
    echo ""
    echo "3. Configure the Extension:"
    echo "   • Go to linkedin.com and log in"
    echo "   • Click the MoScraper extension icon"
    echo "   • Configure your API keys and email settings"
    echo "   • Start scraping directly from LinkedIn!"
    echo ""
    echo "📖 Full setup guide: chrome-extension/README.md"
    echo "🎉 Welcome page will open automatically after installation"
    echo ""
    
    # Try to open the chrome-extension folder in Finder (macOS)
    if [[ "$OSTYPE" == "darwin"* ]]; then
      echo "[INFO] Opening chrome-extension folder in Finder..."
      open chrome-extension
    fi
    
    # Try to open Chrome extensions page
    if command -v open >/dev/null 2>&1; then
      echo "[INFO] Opening Chrome extensions page..."
      open "chrome://extensions/" 2>/dev/null || echo "[INFO] Please manually navigate to chrome://extensions/"
    fi
    ;;
  3)
    echo ""
    echo "🚀 Optimizing Chrome Performance..."
    if [ -f "optimize_chrome.sh" ]; then
      chmod +x optimize_chrome.sh
      ./optimize_chrome.sh
      echo ""
      echo "✅ Chrome optimization complete!"
      echo ""
      echo "Would you like to launch the Streamlit app now? (y/n)"
      read -p "Choice: " launch_app
      if [[ "$launch_app" =~ ^[Yy]$ ]]; then
        if [ -f "app.py" ]; then
          streamlit run app.py
          echo "[INFO] If the browser does not open automatically, visit http://localhost:8501 in your browser."
        else
          echo "[ERROR] app.py not found in the current directory. Please make sure you are in the project folder."
          exit 1
        fi
      else
        echo "You can launch the app later with: streamlit run app.py"
      fi
    else
      echo "[ERROR] optimize_chrome.sh not found in the current directory."
      exit 1
    fi
    ;;
  *)
    echo ""
    echo "[INFO] Invalid choice. Defaulting to Streamlit app..."
    if [ -f "app.py" ]; then
      streamlit run app.py
      echo "[INFO] If the browser does not open automatically, visit http://localhost:8501 in your browser."
    else
      echo "[ERROR] app.py not found in the current directory. Please make sure you are in the project folder."
      exit 1
    fi
    ;;
esac