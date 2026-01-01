#!/usr/bin/env python3

import os
import sys
import urllib.request
import zipfile
import tarfile
import tempfile
import shutil
from pathlib import Path

def download_file(url, filename):
    """Download a file with progress indication"""
    print(f"📥 Downloading {filename}...")
    
    def progress_hook(block_num, block_size, total_size):
        downloaded = block_num * block_size
        if total_size > 0:
            percent = min(100, (downloaded * 100) // total_size)
            print(f"\r   Progress: {percent}%", end="", flush=True)
    
    urllib.request.urlretrieve(url, filename, progress_hook)
    print()  # New line after progress

def extract_ffmpeg_from_zip(zip_path, extract_to, executable_name):
    """Extract FFmpeg from a zip file"""
    with zipfile.ZipFile(zip_path, 'r') as zip_ref:
        # Find the ffmpeg executable
        for file_info in zip_ref.filelist:
            if file_info.filename.endswith(executable_name):
                # Extract just the executable
                with zip_ref.open(file_info) as source:
                    with open(extract_to, 'wb') as target:
                        shutil.copyfileobj(source, target)
                return True
        
        # If not found directly, extract all and search
        temp_extract = tempfile.mkdtemp()
        zip_ref.extractall(temp_extract)
        
        # Search for the executable
        for root, dirs, files in os.walk(temp_extract):
            for file in files:
                if file == executable_name:
                    shutil.copy2(os.path.join(root, file), extract_to)
                    shutil.rmtree(temp_extract)
                    return True
        
        shutil.rmtree(temp_extract)
        return False

def extract_ffmpeg_from_tar(tar_path, extract_to, executable_name):
    """Extract FFmpeg from a tar file"""
    with tarfile.open(tar_path, 'r:*') as tar_ref:
        # Find the ffmpeg executable
        for member in tar_ref.getmembers():
            if member.name.endswith(executable_name) and member.isfile():
                # Extract just the executable
                tar_ref.extract(member, path=tempfile.gettempdir())
                extracted_path = os.path.join(tempfile.gettempdir(), member.name)
                shutil.copy2(extracted_path, extract_to)
                os.remove(extracted_path)
                return True
        
        # If not found directly, extract all and search
        temp_extract = tempfile.mkdtemp()
        tar_ref.extractall(temp_extract)
        
        # Search for the executable
        for root, dirs, files in os.walk(temp_extract):
            for file in files:
                if file == executable_name:
                    shutil.copy2(os.path.join(root, file), extract_to)
                    shutil.rmtree(temp_extract)
                    return True
        
        shutil.rmtree(temp_extract)
        return False

def setup_ffmpeg():
    """Download and setup FFmpeg binaries for all platforms"""
    
    # Get project root
    script_dir = Path(__file__).parent
    project_root = script_dir.parent
    assets_dir = project_root / "assets" / "ffmpeg"
    
    # Create directories
    (assets_dir / "macos").mkdir(parents=True, exist_ok=True)
    (assets_dir / "windows").mkdir(parents=True, exist_ok=True)
    (assets_dir / "linux").mkdir(parents=True, exist_ok=True)
    
    print("🎬 Setting up FFmpeg binaries...")
    print()
    
    # macOS FFmpeg
    print("🍎 Setting up macOS FFmpeg...")
    macos_url = "https://evermeet.cx/ffmpeg/getrelease/zip"
    macos_output = assets_dir / "macos" / "ffmpeg"
    
    with tempfile.NamedTemporaryFile(suffix=".zip", delete=False) as temp_file:
        try:
            download_file(macos_url, temp_file.name)
            if extract_ffmpeg_from_zip(temp_file.name, str(macos_output), "ffmpeg"):
                os.chmod(str(macos_output), 0o755)
                print("✅ macOS FFmpeg ready")
            else:
                print("❌ Failed to extract macOS FFmpeg")
        finally:
            os.unlink(temp_file.name)
    
    print()
    
    # Windows FFmpeg
    print("🪟 Setting up Windows FFmpeg...")
    windows_url = "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl.zip"
    windows_output = assets_dir / "windows" / "ffmpeg.exe"
    
    with tempfile.NamedTemporaryFile(suffix=".zip", delete=False) as temp_file:
        try:
            download_file(windows_url, temp_file.name)
            if extract_ffmpeg_from_zip(temp_file.name, str(windows_output), "ffmpeg.exe"):
                print("✅ Windows FFmpeg ready")
            else:
                print("❌ Failed to extract Windows FFmpeg")
        finally:
            os.unlink(temp_file.name)
    
    print()
    
    # Linux FFmpeg
    print("🐧 Setting up Linux FFmpeg...")
    linux_url = "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-linux64-gpl.tar.xz"
    linux_output = assets_dir / "linux" / "ffmpeg"
    
    with tempfile.NamedTemporaryFile(suffix=".tar.xz", delete=False) as temp_file:
        try:
            download_file(linux_url, temp_file.name)
            if extract_ffmpeg_from_tar(temp_file.name, str(linux_output), "ffmpeg"):
                os.chmod(str(linux_output), 0o755)
                print("✅ Linux FFmpeg ready")
            else:
                print("❌ Failed to extract Linux FFmpeg")
        finally:
            os.unlink(temp_file.name)
    
    print()
    print("🎉 FFmpeg setup complete!")
    print()
    
    # Show file sizes
    print("📁 Downloaded binaries:")
    for platform in ["macos", "windows", "linux"]:
        platform_dir = assets_dir / platform
        for file_path in platform_dir.glob("*"):
            if file_path.is_file():
                size_mb = file_path.stat().st_size / (1024 * 1024)
                print(f"   {platform}/{file_path.name}: {size_mb:.1f} MB")
    
    print()
    print("⚠️  Note: These are large files. Consider using Git LFS:")
    print("   git lfs track 'assets/ffmpeg/**'")
    print("   git add .gitattributes")

if __name__ == "__main__":
    try:
        setup_ffmpeg()
    except KeyboardInterrupt:
        print("\n❌ Setup cancelled by user")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Error: {e}")
        sys.exit(1)