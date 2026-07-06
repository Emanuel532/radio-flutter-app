import urllib.request
import json

url = "https://de1.api.radio-browser.info/json/stations/bycountry/romania"
req = urllib.request.Request(url, headers={'User-Agent': 'RadioFlutterApp/1.0'})

with urllib.request.urlopen(req) as response:
    data = json.loads(response.read().decode())

valid_stations = [s for s in data if s.get('url')]
valid_stations.sort(key=lambda x: x.get('votes', 0), reverse=True)

output = []
seen_names = set()

OVERRIDES = {
    "europa fm": "https://upload.wikimedia.org/wikipedia/commons/e/eb/Logo_Europa_FM_2021.png",
    "west city radio": "http://www.westcityradio.ro/favicon.ico"
}

for s in valid_stations:
    name = s.get('name', '').strip()
    name_lower = name.lower()
    
    if not name or name_lower in seen_names:
        continue
        
    seen_names.add(name_lower)
    
    img = s.get('favicon', '')
    if "wp-content" in img and ("logo" not in img.lower() or not img.endswith((".png", ".jpg", ".jpeg", ".svg"))):
        img = "" 
        
    if name_lower in OVERRIDES:
        img = OVERRIDES[name_lower]
        
    output.append({
        'title': name,
        'url': s.get('url', ''),
        'imageUrl': img,
        'isFavorite': False
    })
    
    if len(output) >= 150: 
        break

if "west city radio" not in seen_names:
    output.insert(0, {
        'title': 'West City Radio',
        'url': 'http://live.westcityradio.ro:8000/mp3',
        'imageUrl': OVERRIDES['west city radio'],
        'isFavorite': False
    })

with open('assets/romania_stations.json', 'w', encoding='utf-8') as f:
    json.dump(output, f, ensure_ascii=False, indent=2)

print(f"Saved {len(output)} unique stations to assets/romania_stations.json")
