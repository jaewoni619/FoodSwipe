#!/usr/bin/env python3
"""
Interactive Food Image Fetcher - COMPLETE WORKING VERSION
Fetches 10 images per food item (5 from Pixabay, 5 from Pexels)
User controls which items to process with refetch capability
"""

import requests
import json
import os
import time
import re
from pathlib import Path
from urllib.parse import urlparse
from typing import List, Dict, Optional, Tuple


class InteractiveFoodImageFetcher:
    def __init__(self, pixabay_api_key: str, pexels_api_key: str, test_folder: str, food_data_folder: str,
                 food_data_bin_folder: str):
        self.pixabay_api_key = pixabay_api_key
        self.pexels_api_key = pexels_api_key

        # Set up the three folders
        self.test_folder = Path(test_folder)  # Where images are initially downloaded
        self.food_data_folder = Path(food_data_folder)  # Where selected images go
        self.food_data_bin_folder = Path(food_data_bin_folder)  # Where rejected images go

        # Create all folders if they don't exist
        self.test_folder.mkdir(parents=True, exist_ok=True)
        self.food_data_folder.mkdir(parents=True, exist_ok=True)
        self.food_data_bin_folder.mkdir(parents=True, exist_ok=True)

        print(f"Test folder (downloads): {self.test_folder}")
        print(f"Food data folder (selected): {self.food_data_folder}")
        print(f"Food data bin folder (rejected): {self.food_data_bin_folder}")

        # API endpoints
        self.pixabay_url = "https://pixabay.com/api/"
        self.pexels_url = "https://api.pexels.com/v1/search"

        # Headers for Pexels
        self.pexels_headers = {
            'Authorization': self.pexels_api_key
        }

        # Rate limiting
        self.request_delay = 0.5

        # Track used images to avoid duplicates during refetches
        self.used_image_urls = {}

        # Session statistics
        self.session_stats = {
            'items_processed': 0,
            'items_skipped': 0,
            'total_images_downloaded': 0,
            'pixabay_images': 0,
            'pexels_images': 0,
            'failed_downloads': 0,
            'refetch_attempts': 0,
            'images_selected': 0,
            'images_rejected': 0
        }

    def clean_filename(self, text: str) -> str:
        """Clean text to be used as filename"""
        cleaned = re.sub(r'[^\w\s-]', '', text)
        cleaned = re.sub(r'[-\s]+', '_', cleaned)
        return cleaned.lower().strip('_')

    def enhance_search_query(self, food_name: str, category: str, attempt: int = 1) -> List[str]:
        """Create enhanced search queries - different for each attempt"""
        queries = []

        if attempt == 1:
            queries = [food_name, f"delicious {food_name}", f"fresh {food_name}", f"gourmet {food_name}"]
        elif attempt == 2:
            queries = [food_name, f"restaurant {food_name}", f"authentic {food_name}", f"traditional {food_name}"]
        elif attempt == 3:
            queries = [food_name, f"{food_name} plate", f"{food_name} bowl", f"{food_name} serving"]
        else:
            queries = [food_name, f"cooking {food_name}", f"homemade {food_name}", f"{food_name} recipe"]

        return queries

    def test_api_connections(self):
        """Test both API connections"""
        print("Testing API connections...")

        # Test Pixabay
        try:
            response = requests.get(
                self.pixabay_url,
                params={'key': self.pixabay_api_key, 'q': 'food', 'per_page': 3},
                timeout=10
            )
            if response.status_code == 200:
                print("✓ Pixabay API working")
            else:
                print(f"✗ Pixabay API error: {response.status_code}")
                return False
        except Exception as e:
            print(f"✗ Pixabay API failed: {e}")
            return False

        # Test Pexels
        try:
            response = requests.get(
                self.pexels_url,
                headers=self.pexels_headers,
                params={'query': 'food', 'per_page': 3},
                timeout=10
            )
            if response.status_code == 200:
                print("✓ Pexels API working")
            else:
                print(f"✗ Pexels API error: {response.status_code}")
                return False
        except Exception as e:
            print(f"✗ Pexels API failed: {e}")
            return False

        return True

    def fetch_pixabay_images(self, food_name: str, category: str, count: int = 5, attempt: int = 1) -> List[str]:
        """Fetch images from Pixabay"""
        print(f"  Fetching from Pixabay (attempt {attempt})...")
        image_urls = []
        queries = self.enhance_search_query(food_name, category, attempt)

        used_urls = self.used_image_urls.get(food_name, set())

        for query in queries:
            if len(image_urls) >= count:
                break

            try:
                params = {
                    'key': self.pixabay_api_key,
                    'q': query,
                    'image_type': 'photo',
                    'category': 'food',
                    'min_width': 640,
                    'min_height': 480,
                    'safesearch': 'true',
                    'order': 'popular',
                    'per_page': 20,
                    'page': attempt
                }

                response = requests.get(self.pixabay_url, params=params, timeout=10)
                response.raise_for_status()
                data = response.json()

                if data.get('totalHits', 0) > 0:
                    for hit in data['hits']:
                        if len(image_urls) >= count:
                            break

                        image_url = hit.get('webformatURL') or hit.get('largeImageURL')
                        if image_url and image_url not in used_urls and image_url not in image_urls:
                            image_urls.append(image_url)

                time.sleep(self.request_delay)

            except Exception as e:
                print(f"    Pixabay error with '{query}': {e}")
                continue

        # Track used URLs
        if food_name not in self.used_image_urls:
            self.used_image_urls[food_name] = set()
        self.used_image_urls[food_name].update(image_urls)

        print(f"    Found {len(image_urls)} Pixabay images")
        return image_urls

    def fetch_pexels_images(self, food_name: str, category: str, count: int = 5, attempt: int = 1) -> List[str]:
        """Fetch images from Pexels"""
        print(f"  Fetching from Pexels (attempt {attempt})...")
        image_urls = []
        queries = self.enhance_search_query(food_name, category, attempt)

        used_urls = self.used_image_urls.get(food_name, set())

        for query in queries:
            if len(image_urls) >= count:
                break

            try:
                params = {
                    'query': query,
                    'per_page': 20,
                    'page': attempt
                }

                response = requests.get(self.pexels_url, headers=self.pexels_headers, params=params, timeout=10)
                response.raise_for_status()
                data = response.json()

                if data.get('photos'):
                    for photo in data['photos']:
                        if len(image_urls) >= count:
                            break

                        src = photo.get('src', {})
                        image_url = src.get('large') or src.get('medium') or src.get('small')

                        if image_url and image_url not in used_urls and image_url not in image_urls:
                            image_urls.append(image_url)

                time.sleep(self.request_delay)

            except Exception as e:
                print(f"    Pexels error with '{query}': {e}")
                continue

        # Track used URLs
        if food_name not in self.used_image_urls:
            self.used_image_urls[food_name] = set()
        self.used_image_urls[food_name].update(image_urls)

        print(f"    Found {len(image_urls)} Pexels images")
        return image_urls

    def download_image(self, url: str, filepath: Path) -> bool:
        """Download image from URL"""
        try:
            print(f"    Downloading: {filepath.name}")
            response = requests.get(url, timeout=30, stream=True)
            response.raise_for_status()

            # Ensure directory exists
            filepath.parent.mkdir(parents=True, exist_ok=True)

            with open(filepath, 'wb') as f:
                for chunk in response.iter_content(chunk_size=8192):
                    f.write(chunk)

            # Verify file was created and has content
            if filepath.exists() and filepath.stat().st_size > 0:
                print(f"    ✓ Saved: {filepath.name} ({filepath.stat().st_size} bytes)")
                return True
            else:
                print(f"    ✗ Failed: {filepath.name} (file empty or not created)")
                return False

        except Exception as e:
            print(f"    ✗ Download failed: {filepath.name} - {e}")
            return False

    def clear_existing_images(self, food_name: str) -> int:
        """Clear existing images for refetch from test folder"""
        clean_name = self.clean_filename(food_name)
        deleted_count = 0

        for i in range(1, 21):
            filename = f"{clean_name}_{i}.jpg"
            filepath = self.test_folder / filename  # Clear from test folder
            if filepath.exists():
                try:
                    filepath.unlink()
                    deleted_count += 1
                except Exception as e:
                    print(f"    Could not delete {filename}: {e}")

        return deleted_count

    def download_images_for_food(self, food_name: str, category: str, attempt: int = 1) -> Tuple[int, int]:
        """Download all images for a food item to TEST FOLDER"""
        clean_name = self.clean_filename(food_name)

        # Clear existing images for refetch
        if attempt > 1:
            deleted_count = self.clear_existing_images(food_name)
            print(f"  Cleared {deleted_count} existing images for refetch")

        # Fetch image URLs
        pixabay_urls = self.fetch_pixabay_images(food_name, category, 5, attempt)
        pexels_urls = self.fetch_pexels_images(food_name, category, 5, attempt)

        total_found = len(pixabay_urls) + len(pexels_urls)
        total_downloaded = 0

        print(f"  Starting downloads to test folder...")

        # Download Pixabay images to TEST FOLDER
        for i, url in enumerate(pixabay_urls, 1):
            filename = f"{clean_name}_{i}.jpg"
            filepath = self.test_folder / filename  # Download to test folder

            if self.download_image(url, filepath):
                total_downloaded += 1
                self.session_stats['pixabay_images'] += 1
            else:
                self.session_stats['failed_downloads'] += 1

        # Download Pexels images to TEST FOLDER
        for i, url in enumerate(pexels_urls, 1):
            filename = f"{clean_name}_{i + 5}.jpg"  # Start from 6
            filepath = self.test_folder / filename  # Download to test folder

            if self.download_image(url, filepath):
                total_downloaded += 1
                self.session_stats['pexels_images'] += 1
            else:
                self.session_stats['failed_downloads'] += 1

        self.session_stats['total_images_downloaded'] += total_downloaded

        print(f"  Download summary: {total_downloaded}/{total_found} images saved to test folder")
        return total_downloaded, total_found

    def select_and_organize_images(self, food_name: str) -> bool:
        """
        Let user select their favorite image from TEST FOLDER and organize into final folders
        Selected image → food_data folder (renamed)
        Rejected images → food_data_bin folder

        Args:
            food_name: Name of the food

        Returns:
            True if successful, False if failed
        """
        clean_name = self.clean_filename(food_name)

        # Find all images for this food item in TEST FOLDER
        available_images = []
        for i in range(1, 21):  # Check up to 20 images
            filename = f"{clean_name}_{i}.jpg"
            filepath = self.test_folder / filename  # Look in test folder
            if filepath.exists():
                available_images.append((i, filename, filepath))

        if not available_images:
            print(f"No images found for {food_name} in test folder")
            return False

        # Show available images
        print(f"\nAvailable images for '{food_name}' in test folder:")
        for img_num, filename, filepath in available_images:
            size_kb = filepath.stat().st_size // 1024
            print(f"   {img_num} = {filename} ({size_kb} KB)")

        # Ask user to select their favorite
        while True:
            try:
                available_numbers = [img[0] for img in available_images]
                choices_str = "/".join(map(str, available_numbers))

                choice = input(f"\nWhich image do you want to keep? ({choices_str}): ").strip()
                selected_num = int(choice)

                if selected_num in available_numbers:
                    break
                else:
                    print(f"Please choose from available numbers: {choices_str}")

            except ValueError:
                print("Please enter a valid number")

        # Find the selected image
        selected_image = None
        for img_num, filename, filepath in available_images:
            if img_num == selected_num:
                selected_image = (img_num, filename, filepath)
                break

        if not selected_image:
            print("Error: Selected image not found")
            return False

        print(f"\nSelected: {selected_image[1]}")

        # Move rejected images to food_data_bin folder
        moved_to_bin_count = 0
        for img_num, filename, filepath in available_images:
            if img_num != selected_num:
                try:
                    # Move to food_data_bin folder with same name
                    bin_path = self.food_data_bin_folder / filename
                    filepath.rename(bin_path)
                    moved_to_bin_count += 1
                    print(f"  Moved to bin: {filename}")
                except Exception as e:
                    print(f"  Error moving {filename} to bin: {e}")

        # Move selected image to food_data folder and rename it (remove number)
        try:
            selected_filepath = selected_image[2]
            new_filename = f"{clean_name}.jpg"  # Remove the number
            final_path = self.food_data_folder / new_filename

            # If target already exists in food_data folder, remove it first
            if final_path.exists():
                final_path.unlink()

            selected_filepath.rename(final_path)
            print(f"  Moved and renamed selected image: {selected_image[1]} -> {new_filename}")
            print(f"  Final location: {final_path}")

            # Update statistics
            self.session_stats['images_selected'] += 1
            self.session_stats['images_rejected'] += moved_to_bin_count

            print(f"\nOrganization complete:")
            print(f"  ✓ Selected image: {new_filename} → {self.food_data_folder}")
            print(f"  ✓ Moved {moved_to_bin_count} images → {self.food_data_bin_folder}")
            print(f"  ✓ Test folder cleared for next item")

            return True

        except Exception as e:
            print(f"Error moving selected image to food_data folder: {e}")
            return False

    def process_food_item(self, food_item: Dict, item_index: int, total_items: int) -> bool:
        """Process a single food item with interactive controls"""
        food_name = food_item.get('name', '')
        category = food_item.get('category', '')
        food_id = food_item.get('id', '')

        if not food_name:
            print(f"Skipping item with missing name: {food_item}")
            return False

        # Display current item info
        print(f"\n{'=' * 80}")
        print(f"ITEM {item_index}/{total_items}: {food_name}")
        print(f"Category: {category}")
        print(f"ID: {food_id}")

        # Check existing images in TEST FOLDER
        clean_name = self.clean_filename(food_name)
        existing_count = 0
        for i in range(1, 21):
            filename = f"{clean_name}_{i}.jpg"
            filepath = self.test_folder / filename  # Check test folder
            if filepath.exists():
                existing_count += 1

        if existing_count > 0:
            print(f"Found {existing_count} existing images")

        attempt = 1

        # Main interaction loop
        while True:
            print(f"\nChoose an option:")
            print(f"   1 = Fetch images for '{food_name}' {'(attempt ' + str(attempt) + ')' if attempt > 1 else ''}")
            print(f"   2 = Skip '{food_name}' and move to next item")
            if existing_count > 0 or attempt > 1:
                print(f"   3 = Refetch different images (replace current ones)")
            print(f"   q = Quit program")

            choice = input(
                f"\nYour choice ({'1/2/3/q' if existing_count > 0 or attempt > 1 else '1/2/q'}): ").strip().lower()

            if choice == '1' or choice == '3':
                if choice == '3':
                    attempt += 1
                    self.session_stats['refetch_attempts'] += 1

                print(f"\nFetching images for '{food_name}' (attempt {attempt})...")
                downloaded, found = self.download_images_for_food(food_name, category, attempt)
                print(f"\nCompleted '{food_name}': {downloaded}/{found} images downloaded")

                # FIXED: Satisfaction check loop
                satisfaction_loop = True
                while satisfaction_loop:
                    print(f"\nAre you satisfied with these images?")
                    print(f"   1 = Yes, move to next item")
                    print(f"   2 = No, fetch different images (refetch)")
                    print(f"   3 = Let me check the folder first")

                    satisfaction = input(f"\nYour choice (1/2/3): ").strip()

                    if satisfaction == '1':
                        print(f"Great! Now let's organize the images.")

                        # NEW: Image selection and organization
                        if self.select_and_organize_images(food_name):
                            print(f"Images organized successfully!")
                            self.session_stats['items_processed'] += 1
                            return True
                        else:
                            print(f"Error organizing images. Please try again.")
                            # Continue satisfaction loop to try again
                            continue
                    elif satisfaction == '2':
                        print(f"Preparing to refetch different images...")
                        attempt += 1
                        self.session_stats['refetch_attempts'] += 1
                        satisfaction_loop = False  # Exit satisfaction loop, continue main loop
                    elif satisfaction == '3':
                        print(f"Check your images in test folder: {self.test_folder}")
                        print(f"Look for files starting with: {clean_name}_")
                        input(f"\nPress Enter when ready to continue...")
                        # Continue satisfaction loop
                    else:
                        print("Invalid choice. Please enter 1, 2, or 3")

                # Continue main loop for refetch
                continue

            elif choice == '2':
                print(f"Skipping '{food_name}'")
                self.session_stats['items_skipped'] += 1
                return False

            elif choice == 'q':
                print(f"\nQuitting program.")
                self.print_session_stats()
                exit(0)
            else:
                print("Invalid choice. Please try again.")

    def get_start_position(self, food_list: List[Dict]) -> int:
        """Ask user where to start"""
        print(f"\nFood List Summary:")
        print(f"   Total items: {len(food_list)}")
        print(f"   First item: {food_list[0]['name']} ({food_list[0]['category']})")
        print(f"   Last item: {food_list[-1]['name']} ({food_list[-1]['category']})")

        print(f"\nSample items:")
        for i in range(min(5, len(food_list))):
            item = food_list[i]
            print(f"   {i + 1}. {item['name']} ({item['category']})")
        if len(food_list) > 5:
            print(f"   ... and {len(food_list) - 5} more items")

        while True:
            try:
                print(f"\nWhere would you like to start?")
                print(f"   Enter a number from 1 to {len(food_list)}")
                print(f"   Or press Enter to start from the beginning")

                user_input = input(f"\nStart position: ").strip()

                if not user_input:
                    return 0

                start_pos = int(user_input)
                if 1 <= start_pos <= len(food_list):
                    print(f"Starting from item {start_pos}: {food_list[start_pos - 1]['name']}")
                    return start_pos - 1
                else:
                    print(f"Please enter a number between 1 and {len(food_list)}")

            except ValueError:
                print("Please enter a valid number")

    def print_session_stats(self):
        """Print session statistics"""
        print(f"\nSESSION STATISTICS")
        print(f"{'=' * 60}")
        print(f"Items processed: {self.session_stats['items_processed']}")
        print(f"Items skipped: {self.session_stats['items_skipped']}")
        print(f"Total images downloaded: {self.session_stats['total_images_downloaded']}")
        print(f"  - Pixabay images: {self.session_stats['pixabay_images']}")
        print(f"  - Pexels images: {self.session_stats['pexels_images']}")
        print(f"Failed downloads: {self.session_stats['failed_downloads']}")
        print(f"Refetch attempts: {self.session_stats['refetch_attempts']}")
        print(f"Images selected: {self.session_stats['images_selected']}")
        print(f"Images moved to bin: {self.session_stats['images_rejected']}")
        print(f"Test folder: {self.test_folder}")
        print(f"Selected images saved to: {self.food_data_folder}")
        print(f"Rejected images saved to: {self.food_data_bin_folder}")

    def run_interactive_session(self, json_file_path: str) -> None:
        """Run the interactive session"""
        try:
            with open(json_file_path, 'r', encoding='utf-8') as f:
                food_list = json.load(f)

            if not isinstance(food_list, list):
                raise ValueError("JSON file should contain a list of food items")

            print(f"INTERACTIVE FOOD IMAGE FETCHER")
            print(f"{'=' * 60}")
            print(f"Test folder: {self.test_folder}")
            print(f"Food data folder: {self.food_data_folder}")
            print(f"Food data bin folder: {self.food_data_bin_folder}")
            print(f"Total food items: {len(food_list)}")
            print(f"Images per item: 10 (5 Pixabay + 5 Pexels)")
            print(f"Workflow: Test → Select → food_data (selected) + food_data_bin (rejected)")

            # Test API connections first
            if not self.test_api_connections():
                print("API connection failed. Please check your API keys.")
                return

            # Get starting position
            start_index = self.get_start_position(food_list)

            print(f"\nStarting interactive session...")
            print(f"Controls: 1=Fetch, 2=Skip, 3=Refetch, q=Quit")

            # Process items
            for i in range(start_index, len(food_list)):
                self.process_food_item(food_list[i], i + 1, len(food_list))

            print(f"\nReached the end of the list!")
            self.print_session_stats()

        except Exception as e:
            print(f"Error: {e}")
            return


def main():
    """Main function"""

    # ====== CONFIGURATION - UPDATE THESE VALUES ======
    PIXABAY_API_KEY = "51346834-336f9e8e7eb4bb87cb50bca3a"
    PEXELS_API_KEY = "gI6Ma88tD2Vv6jE8etqOueqIZ9zNQRs9VgumID5xQw5Qv3db9c200thP"

    # NEW 3-FOLDER WORKFLOW
    TEST_FOLDER = "/Users/jangjaewon/Desktop/food_test"  # ← UPDATE THIS (where images are downloaded)
    FOOD_DATA_FOLDER = "/Users/jangjaewon/Desktop/food_data"  # ← UPDATE THIS (selected images)
    FOOD_DATA_BIN_FOLDER = "/Users/jangjaewon/Desktop/food_data_bin"  # ← UPDATE THIS (rejected images)

    JSON_FILE_PATH = "/Users/jangjaewon/Desktop/Bearly Coding Lab/projects/foodswipe_bundle/pic_autoamtion/food_list.json"  # ← UPDATE THIS
    # ====== END CONFIGURATION ======

    # Validation
    if PEXELS_API_KEY == "YOUR_PEXELS_API_KEY_HERE":
        print("Please update PEXELS_API_KEY with your actual API key")
        print("Get it from: https://www.pexels.com/api/")
        return

    if not os.path.exists(JSON_FILE_PATH):
        print(f"JSON file not found: {JSON_FILE_PATH}")
        return

    # Create and run the fetcher with 3-folder workflow
    fetcher = InteractiveFoodImageFetcher(
        pixabay_api_key=PIXABAY_API_KEY,
        pexels_api_key=PEXELS_API_KEY,
        test_folder=TEST_FOLDER,
        food_data_folder=FOOD_DATA_FOLDER,
        food_data_bin_folder=FOOD_DATA_BIN_FOLDER
    )

    fetcher.run_interactive_session(JSON_FILE_PATH)


if __name__ == "__main__":
    main()