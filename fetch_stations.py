import urllib.request
import json

url = "https://de1.api.radio-browser.info/json/stations/bycountry/romania"
req = urllib.request.Request(url, headers={'User-Agent': 'RadioFlutterApp/1.0'})

with urllib.request.urlopen(req) as response:
    data = json.loads(response.read().decode())

# Filter stations that have a valid url and a favicon
valid_stations = [s for s in data if s.get('url') and s.get('favicon')]

# Sort by votes descending to get the most popular ones
valid_stations.sort(key=lambda x: x.get('votes', 0), reverse=True)

# Take the top 100
top_stations = valid_stations[:100]

# Map to our app's format
output = []
for s in top_stations:
    output.append({
        'title': s.get('name', '').strip(),
        'url': s.get('url', ''),
        'imageUrl': s.get('favicon', ''),
        'isFavorite': False
    })

with open('assets/romania_stations.json', 'w', encoding='utf-8') as f:
    json.dump(output, f, ensure_ascii=False, indent=2)

print(f"Saved {len(output)} stations to assets/romania_stations.json")
