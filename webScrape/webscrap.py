import requests
from bs4 import BeautifulSoup
import csv

def scrape_exercises():
    url = "https://liftmanual.com/strength/"
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
    }

    try:
        response = requests.get(url, headers=headers)
        response.raise_for_status()
        soup = BeautifulSoup(response.text, 'html.parser')

        # Find the main container where exercises are listed
        # Based on the site structure, they are usually within entry-content or specific list tags
        exercises = []
        
        # Most exercises on this page are within <a> tags or <li> tags inside the main content
        for item in soup.find_all('a'):
            # Filter for links that look like exercise paths or are within the list area
            name = item.get_text(strip=True)
            link = item.get('href', '')
            
            # Simple heuristic: filter out navigation links and keep exercise-like strings
            if "/exercise/" in link or (len(name) > 3 and name[0].isalnum()):
                if name not in ["Strength", "Stretching", "Cardio", "Routines", "Guides"]:
                    exercises.append(name)

        # Remove duplicates and sort
        unique_exercises = sorted(list(set(exercises)))

        # Export to CSV
        with open('lift_manual_workouts.csv', 'w', newline='', encoding='utf-8') as f:
            writer = csv.writer(f)
            writer.writerow(['Exercise Name'])
            for ex in unique_exercises:
                writer.writerow([ex])
        
        print(f"Success! {len(unique_exercises)} exercises exported to lift_manual_workouts.csv")

    except Exception as e:
        print(f"An error occurred: {e}")

if __name__ == "__main__":
    scrape_exercises()