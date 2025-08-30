import requests
import json
import os
import time
import re
from pathlib import Path
from urllib.parse import urlparse
from typing import List, Dict, Optional, Tuple


class FoodImageFetcher:
    def __init__(self, pixabay_api_key: str, pexels_api_key: str, output_folder: str):
        """
        Initialize the Food Image Fetcher

        Args:
            pixabay_api_key: Your Pixabay API key
            pexels_api_key: Your Pexels API key
            output_folder: Absolute path where images will be saved
        """
        self.pixabay_api_key = pixabay_api_key
        self.pexels_api_key = pexels_api_key
        self.output_folder = Path(output_folder)

        # Create output folder if it doesn't exist
        self.output_folder.mkdir(parents=True, exist_ok=True)

        # API endpoints
        self.pixabay_url = "https://pixabay.com/api/"
        self.pexels_url = "https://api.pexels.com/v1/search"

        # Headers for Pexels
        self.pexels_headers = {
            'Authorization': self.pexels_api_key
        }

        # Rate limiting (to be respectful to APIs)
        self.request_delay = 1  # seconds between requests

        # Statistics
        self.stats = {
            'total_foods': 0,
            'successful_pixabay': 0,
            'successful_pexels': 0,
            'failed_pixabay': 0,
            'failed_pexels': 0
        }

    def clean_filename(self, text: str) -> str:
        """
        Clean text to be used as filename

        Args:
            text: Original text

        Returns:
            Cleaned filename-safe string
        """
        # Remove special characters and replace spaces with underscores
        cleaned = re.sub(r'[^\w\s-]', '', text)
        cleaned = re.sub(r'[-\s]+', '_', cleaned)
        return cleaned.lower().strip('_')

    def enhance_search_query(self, food_name: str, category: str) -> List[str]:
        """
        Create enhanced search queries for better image results

        Args:
            food_name: Name of the food
            category: Category of the food

        Returns:
            List of search queries to try
        """
        queries = []

        # Primary query - just the food name
        queries.append(food_name)

        # Add descriptive terms for better food imagery
        descriptive_terms = ["delicious", "fresh", "gourmet", "tasty"]
        for term in descriptive_terms:
            queries.append(f"{term} {food_name}")

        # Category-specific enhancements
        category_lower = category.lower()
        if "pizza" in category_lower:
            queries.append(f"{food_name} slice")
            queries.append(f"{food_name} cheese melting")
        elif "dessert" in category_lower:
            queries.append(f"{food_name} sweet")
            queries.append(f"{food_name} dessert")
        elif "breakfast" in category_lower:
            queries.append(f"{food_name} breakfast")
            queries.append(f"{food_name} morning")
        elif any(x in category_lower for x in ["mexican", "italian", "chinese", "korean", "thai"]):
            queries.append(f"{food_name} {category_lower}")
            queries.append(f"authentic {food_name}")

        return queries

    def fetch_pixabay_image(self, food_name: str, category: str) -> Optional[str]:
        """
        Fetch image from Pixabay API

        Args:
            food_name: Name of the food
            category: Category of the food

        Returns:
            URL of the best image found, or None if failed
        """
        queries = self.enhance_search_query(food_name, category)

        for query in queries:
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
                    'per_page': 20  # Get more options to choose from
                }

                response = requests.get(self.pixabay_url, params=params, timeout=10)
                response.raise_for_status()

                data = response.json()

                if data['totalHits'] > 0:
                    # Sort by likes and views to get the best quality image
                    hits = data['hits']

                    # Filter for food-related tags and higher quality metrics
                    filtered_hits = []
                    food_keywords = ['food', 'eat', 'meal', 'dish', 'cuisine', 'cooking', 'delicious', 'fresh']

                    for hit in hits:
                        tags = hit.get('tags', '').lower()
                        # Check if tags contain food-related keywords
                        if any(keyword in tags for keyword in food_keywords) or any(
                                word in tags for word in food_name.lower().split()):
                            # Calculate a quality score based on views, likes, and downloads
                            quality_score = (hit.get('views', 0) * 0.1 +
                                             hit.get('likes', 0) * 10 +
                                             hit.get('downloads', 0) * 5)
                            hit['quality_score'] = quality_score
                            filtered_hits.append(hit)

                    if filtered_hits:
                        # Sort by quality score
                        filtered_hits.sort(key=lambda x: x.get('quality_score', 0), reverse=True)
                        best_hit = filtered_hits[0]

                        # Prefer webformatURL for good quality, fallback to largeImageURL
                        image_url = best_hit.get('webformatURL') or best_hit.get('largeImageURL')
                        if image_url:
                            print(f"✓ Found Pixabay image for '{food_name}' with query '{query}'")
                            return image_url

                time.sleep(self.request_delay)

            except Exception as e:
                print(f"✗ Pixabay error for '{food_name}' with query '{query}': {e}")
                time.sleep(self.request_delay)
                continue

        return None

    def fetch_pexels_image(self, food_name: str, category: str) -> Optional[str]:
        """
        Fetch image from Pexels API

        Args:
            food_name: Name of the food
            category: Category of the food

        Returns:
            URL of the best image found, or None if failed
        """
        queries = self.enhance_search_query(food_name, category)

        for query in queries:
            try:
                params = {
                    'query': query,
                    'per_page': 20,  # Get more options
                    'orientation': 'all'
                }

                response = requests.get(
                    self.pexels_url,
                    headers=self.pexels_headers,
                    params=params,
                    timeout=10
                )
                response.raise_for_status()

                data = response.json()

                if data.get('photos') and len(data['photos']) > 0:
                    photos = data['photos']

                    # Filter for better food images by checking alt text and photographer
                    filtered_photos = []
                    food_keywords = ['food', 'eat', 'meal', 'dish', 'cuisine', 'cooking', 'delicious', 'fresh', 'plate',
                                     'bowl']

                    for photo in photos:
                        alt_text = photo.get('alt', '').lower()
                        # Check if alt text is relevant to food
                        if (any(keyword in alt_text for keyword in food_keywords) or
                                any(word in alt_text for word in food_name.lower().split()) or
                                not alt_text):  # Include photos without alt text as fallback

                            # Prefer higher resolution images
                            width = photo.get('width', 0)
                            height = photo.get('height', 0)
                            quality_score = width * height
                            photo['quality_score'] = quality_score
                            filtered_photos.append(photo)

                    if filtered_photos:
                        # Sort by quality score (resolution)
                        filtered_photos.sort(key=lambda x: x.get('quality_score', 0), reverse=True)
                        best_photo = filtered_photos[0]

                        # Use medium size for good balance of quality and file size
                        src = best_photo.get('src', {})
                        image_url = src.get('large') or src.get('medium') or src.get('small')

                        if image_url:
                            print(f"✓ Found Pexels image for '{food_name}' with query '{query}'")
                            return image_url

                time.sleep(self.request_delay)

            except Exception as e:
                print(f"✗ Pexels error for '{food_name}' with query '{query}': {e}")
                time.sleep(self.request_delay)
                continue

        return None

    def download_image(self, url: str, filepath: Path) -> bool:
        """
        Download image from URL to filepath

        Args:
            url: Image URL
            filepath: Local file path to save image

        Returns:
            True if successful, False otherwise
        """
        try:
            response = requests.get(url, timeout=30)
            response.raise_for_status()

            with open(filepath, 'wb') as f:
                f.write(response.content)

            # Verify the file was created and has content
            if filepath.exists() and filepath.stat().st_size > 0:
                return True
            else:
                return False

        except Exception as e:
            print(f"✗ Download error for {filepath.name}: {e}")
            return False

    def process_food_item(self, food_item: Dict) -> Tuple[bool, bool]:
        """
        Process a single food item to fetch and download images

        Args:
            food_item: Dictionary containing food information

        Returns:
            Tuple of (pixabay_success, pexels_success)
        """
        food_name = food_item.get('name', '')
        category = food_item.get('category', '')
        food_id = food_item.get('id', '')

        if not food_name:
            print(f"✗ Skipping item with missing name: {food_item}")
            return False, False

        print(f"\n🍽️  Processing: {food_name} ({category})")

        # Clean filename
        clean_name = self.clean_filename(food_name)

        # Define file paths
        pixabay_filename = f"{clean_name}_1.jpg"
        pexels_filename = f"{clean_name}_2.jpg"

        pixabay_filepath = self.output_folder / pixabay_filename
        pexels_filepath = self.output_folder / pexels_filename

        pixabay_success = False
        pexels_success = False

        # Skip if files already exist
        if pixabay_filepath.exists():
            print(f"⏭️  Pixabay image already exists: {pixabay_filename}")
            pixabay_success = True
        else:
            # Fetch and download Pixabay image
            pixabay_url = self.fetch_pixabay_image(food_name, category)
            if pixabay_url:
                pixabay_success = self.download_image(pixabay_url, pixabay_filepath)
                if pixabay_success:
                    print(f"✅ Downloaded Pixabay: {pixabay_filename}")
                else:
                    print(f"✗ Failed to download Pixabay image for {food_name}")
            else:
                print(f"✗ No Pixabay image found for {food_name}")

        if pexels_filepath.exists():
            print(f"⏭️  Pexels image already exists: {pexels_filename}")
            pexels_success = True
        else:
            # Fetch and download Pexels image
            pexels_url = self.fetch_pexels_image(food_name, category)
            if pexels_url:
                pexels_success = self.download_image(pexels_url, pexels_filepath)
                if pexels_success:
                    print(f"✅ Downloaded Pexels: {pexels_filename}")
                else:
                    print(f"✗ Failed to download Pexels image for {food_name}")
            else:
                print(f"✗ No Pexels image found for {food_name}")

        return pixabay_success, pexels_success

    def process_food_list(self, json_file_path: str) -> None:
        """
        Process the entire food list from JSON file

        Args:
            json_file_path: Path to the JSON file containing food list
        """
        try:
            with open(json_file_path, 'r', encoding='utf-8') as f:
                food_list = json.load(f)

            if not isinstance(food_list, list):
                raise ValueError("JSON file should contain a list of food items")

            self.stats['total_foods'] = len(food_list)
            print(f"🚀 Starting to process {len(food_list)} food items...")
            print(f"📁 Output folder: {self.output_folder}")

            for i, food_item in enumerate(food_list, 1):
                print(f"\n{'=' * 60}")
                print(f"Progress: {i}/{len(food_list)}")

                pixabay_success, pexels_success = self.process_food_item(food_item)

                # Update statistics
                if pixabay_success:
                    self.stats['successful_pixabay'] += 1
                else:
                    self.stats['failed_pixabay'] += 1

                if pexels_success:
                    self.stats['successful_pexels'] += 1
                else:
                    self.stats['failed_pexels'] += 1

                # Small delay between items to be respectful
                time.sleep(0.5)

        except Exception as e:
            print(f"✗ Error processing food list: {e}")
            return

        # Print final statistics
        self.print_statistics()

    def print_statistics(self) -> None:
        """Print final statistics"""
        print(f"\n{'=' * 60}")
        print("📊 FINAL STATISTICS")
        print(f"{'=' * 60}")
        print(f"Total food items processed: {self.stats['total_foods']}")
        print(f"Pixabay images - Success: {self.stats['successful_pixabay']}, Failed: {self.stats['failed_pixabay']}")
        print(f"Pexels images - Success: {self.stats['successful_pexels']}, Failed: {self.stats['failed_pexels']}")

        if self.stats['total_foods'] > 0:
            pixabay_rate = (self.stats['successful_pixabay'] / self.stats['total_foods']) * 100
            pexels_rate = (self.stats['successful_pexels'] / self.stats['total_foods']) * 100
            print(f"Pixabay success rate: {pixabay_rate:.1f}%")
            print(f"Pexels success rate: {pexels_rate:.1f}%")

        print(f"Images saved to: {self.output_folder}")


def main():
    """
    Main function to run the food image fetcher
    """
    # Configuration - UPDATE THESE VALUES
    PIXABAY_API_KEY = "51346834-336f9e8e7eb4bb87cb50bca3a"  # Your Pixabay API key
    PEXELS_API_KEY = "gI6Ma88tD2Vv6jE8etqOueqIZ9zNQRs9VgumID5xQw5Qv3db9c200thP"  # Get from https://www.pexels.com/api/

    # SET YOUR DESIRED OUTPUT FOLDER PATH HERE
    OUTPUT_FOLDER = "/Users/jangjaewon/Desktop/food_data"  # Update this to your absolute path

    # Path to your JSON file with food list
    JSON_FILE_PATH = "food_list.json"  # Update this to your JSON file path

    # Validate configuration
    if PEXELS_API_KEY == "YOUR_PEXELS_API_KEY_HERE":
        print("❌ Please update PEXELS_API_KEY with your actual API key")
        print("   Get it from: https://www.pexels.com/api/")
        return

    if OUTPUT_FOLDER == "/path/to/your/desired/folder":
        print("❌ Please update OUTPUT_FOLDER with your desired absolute path")
        return

    if not os.path.exists(JSON_FILE_PATH):
        print(f"❌ JSON file not found: {JSON_FILE_PATH}")
        print("   Please make sure the food list JSON file exists")
        return

    # Create and run the fetcher
    fetcher = FoodImageFetcher(
        pixabay_api_key=PIXABAY_API_KEY,
        pexels_api_key=PEXELS_API_KEY,
        output_folder=OUTPUT_FOLDER
    )

    print("🍕 Food Image Fetcher Started!")
    print("=" * 60)

    fetcher.process_food_list(JSON_FILE_PATH)

    print("\n🎉 Food Image Fetcher Completed!")


if __name__ == "__main__":
    main()