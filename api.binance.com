import requests
import csv
from datetime import datetime

URL = "https://api.binance.com/api/v3/klines"
PARAMS = {
    "symbol": "BTCUSDT",
    "interval": "1d",
    "limit": 1000
}

response = requests.get(URL, params=PARAMS)
response.raise_for_status()
klines = response.json()

with open("btc_usdt_daily.csv", "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(["date", "open"])

    for k in klines:
        date = datetime.utcfromtimestamp(k[0] / 1000).strftime("%Y-%m-%d")
        open_price = k[1]
        close_price = k[4]

        writer.writerow([date, open_price])

print("CSV файл успешно создан: btc_usdt_daily.csv")
