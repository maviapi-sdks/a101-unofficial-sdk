# A101 Unofficial SDK

Unofficial **A101 API** client for Python, JavaScript/TypeScript, Go, PHP, Ruby, Java and C#. Grocery products from A101 Kapıda (A101 online grocery): names, store prices, discount labels and stock, browsable by category.

- **3 endpoints**, each returning JSON, with one method per endpoint in every language.
- **Works with no setup.** With no key, a client uses a shared demo key (30 requests a minute and 300 a day per network).
- **Your own key lifts the limit.** [Create a free key](https://maviapi.com/sign-up?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101): a 7-day trial with 5,000 credits, no card.
- **Kept working.** The API is hosted by [maviapi](https://maviapi.com/apis/a101?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101), which monitors it and repairs it when the website changes.

> This project is not affiliated with, endorsed by or sponsored by A101 (a101.com.tr). All trademarks belong to their owners.

## Quick start

### Python

```bash
pip install "git+https://github.com/maviapi-sdks/a101-unofficial-sdk#subdirectory=python"
```

```python
from a101_sdk import A101Client

client = A101Client()  # or A101Client("mvk_live_...")
result = client.categories_products_by_category(category="sut-urunleri-kahvaltilik", limit=10)
print(result)
```

### JavaScript / TypeScript

```bash
npm install github:maviapi-sdks/a101-unofficial-sdk
```

```javascript
import { A101Client } from "a101-unofficial-sdk";

const client = new A101Client(); // or new A101Client({ apiKey: "mvk_live_..." })
const result = await client.categoriesProductsByCategory({ category: "sut-urunleri-kahvaltilik", limit: 10 });
console.log(result);
```

### Go

```bash
go get github.com/maviapi-sdks/a101-unofficial-sdk
```

```go
package main

import (
	"context"
	"fmt"
	"log"

	a101 "github.com/maviapi-sdks/a101-unofficial-sdk"
)

func main() {
	client := a101.New("") // or a101.New("mvk_live_...")
	result, err := client.CategoriesProductsByCategory(context.Background(), a101.Params{"category": "sut-urunleri-kahvaltilik", "limit": 10})
	if err != nil {
		log.Fatal(err)
	}
	fmt.Println(string(result))
}
```

### PHP

```bash
composer config repositories.a101-unofficial-sdk vcs https://github.com/maviapi-sdks/a101-unofficial-sdk
composer require maviapi-sdks/a101-unofficial-sdk:dev-main
```

```php
<?php

require 'vendor/autoload.php';

use A101Sdk\A101Client;

$client = new A101Client(); // or new A101Client('mvk_live_...')
$result = $client->categoriesProductsByCategory(category: 'sut-urunleri-kahvaltilik', limit: 10);
print_r($result);
```

### Ruby

```ruby
# Gemfile
gem "a101_sdk", git: "https://github.com/maviapi-sdks/a101-unofficial-sdk", branch: "main"
```

```ruby
require "a101_sdk"

client = A101Sdk::Client.new # or A101Sdk::Client.new(api_key: "mvk_live_...")
result = client.categories_products_by_category(category: "sut-urunleri-kahvaltilik", limit: 10)
puts result
```

### Java

```xml
<!-- pom.xml: the JitPack repository, then the dependency -->
<repository>
  <id>jitpack.io</id>
  <url>https://jitpack.io</url>
</repository>

<dependency>
  <groupId>com.github.maviapi-sdks</groupId>
  <artifactId>a101-unofficial-sdk</artifactId>
  <version>main-SNAPSHOT</version>
</dependency>
```

The client is one file with no dependencies, so you can also copy [`A101Client.java`](java/src/main/java/com/maviapi/a101/A101Client.java) into your project.

```java
import com.maviapi.a101.A101Client;
import java.util.Map;

public class Example {
    public static void main(String[] args) {
        A101Client client = new A101Client(); // or new A101Client("mvk_live_...")
        String json = client.categoriesProductsByCategory(Map.of("category", "sut-urunleri-kahvaltilik", "limit", 10));
        System.out.println(json);
    }
}
```

### C#

```bash
git clone https://github.com/maviapi-sdks/a101-unofficial-sdk
dotnet add reference a101-unofficial-sdk/csharp/A101Sdk.csproj
```

The client is one file with no dependencies, so you can also copy [`A101Client.cs`](csharp/A101Client.cs) into your project.

```csharp
using A101Sdk;

var client = new A101Client(); // or new A101Client("mvk_live_...")
var result = await client.CategoriesProductsByCategoryAsync(new Dictionary<string, object?> { ["category"] = "sut-urunleri-kahvaltilik", ["limit"] = 10 });
Console.WriteLine(result);
```

## Endpoints

| Endpoint | What it returns | Credits per call |
|---|---|---|
| [`GET /categories`](#get-categories) | All grocery categories of A101 Kapıda (fruit and vegetables, dairy, bakery, drinks...), in the site's menu order. | 5 |
| [`GET /categories/{category}/products`](#get-categoriescategoryproducts) | Every grocery product in an A101 Kapıda category or subcategory, in the site's own order (by subcategory). | 5 |
| [`GET /products/{id}`](#get-productsid) | One A101 Kapıda grocery product by its product id. | 5 |

Try each one in the browser on the [A101 API page](https://maviapi.com/apis/a101?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101).

## Authentication

A client takes the key you give it. With none, it reads the `MAVIAPI_API_KEY` environment variable, and then uses the shared demo key (30 requests a minute and 300 a day per network). To get your own, [sign up](https://maviapi.com/sign-up?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101) and create a key on the [keys page](https://maviapi.com/dashboard/keys). A successful request uses the credits its endpoint lists; a failed request is free. Plans are on the [pricing page](https://maviapi.com/pricing?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101).

## Errors

A request the API answers with an error status raises an `ApiError` (in Go, returns an `*Error`) with the HTTP status, a machine-readable code and a message. In Java it carries the status and the response body.

| Status | Code | Meaning |
|---|---|---|
| 400 | `bad_request` | A parameter is missing or cannot be used (`bad_request`), or, with the `x-maviapi-strict: 1` request header, a query param the operation does not take was sent (`unknown_param`, with the names in `params`). |
| 401 | `missing_api_key` | No API key was sent, or the key is invalid or revoked (`missing_api_key`, `invalid_api_key`). |
| 402 | `credit_limit_reached` | The plan's credits for this period are used up. |
| 403 | `account_banned` | The account that owns the key is suspended. |
| 410 | `cursor_expired` | The stored copy of the list this cursor walks is gone. Start the list again without cursor. |
| 429 | `rate_limited` | Too many requests for this key (`rate_limited`), or too many at once for its plan (`concurrency_limited`). Wait the number of seconds in `Retry-After`. |
| 502 | `scrape_failed` | The source site could not be read this time. Retrying later usually works. |

## Endpoint reference

Base URL: `https://api.maviapi.com/v1/sites/a101`. API version 2026-12-05. The same contract is in [`openapi.json`](openapi.json).

### `GET /categories`

All grocery categories of A101 Kapıda (fruit and vegetables, dairy, bakery, drinks...), in the site's menu order. Each id or slug can be used as {category} in /categories/{category}/products.

Each successful request uses 5 credits.

An answer is kept up to 6 hours and given again to the same request; `age` (or the `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or `max_age=0` to read the site now.

Methods: `categories` (Python, JavaScript/TypeScript, PHP, Ruby, Java) · `Categories` (Go) · `CategoriesAsync` (C#)

Parameters:

- `q` (string, optional): only categories whose name or slug contains this text, case and Turkish accents ignored (e.g. "süt").
- `limit` (integer, optional): Rows in one page, 1 to 200 (default 50).
- `offset` (integer, optional): Rows to skip before the page starts (default 0).
- `fields` (string, optional): Row fields to keep in a list answer, comma separated (at most 50). A dot reaches into an object, or into each object of an array (venue.city). A name no row has is a 400 that lists the fields a row has.
- `cursor` (string, optional): pagination.next_cursor of the previous page, sent with the same other params: the next page of the same stored copy of the list, so a walk never skips or repeats a row when the cache refreshes or the site reorders. A cursor for other params is 400 invalid_cursor; a copy that is gone is 410 cursor_expired (start again without cursor).
- `max_age` (integer, optional): Serve a stored answer only when it was read at most this many seconds ago (0 to 86400); older, the site is read again. Without it a stored answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is refresh=true. Any other value is 400 invalid_max_age.

<details>
<summary>Example response</summary>

```json
{
  "data": {
    "categories": [
      {
        "id": "C01",
        "name": "Meyve, Sebze",
        "slug": "meyve-sebze",
        "url": "https://www.a101.com.tr/kapida/meyve-sebze",
        "image": "https://cdn2.a101.com.tr/dbmk89vnr/CALL/Image/get/HYsbjHAM6O_200x200.png"
      }
    ],
    "total": 16,
    "pagination": {
      "count": 16,
      "has_more": false,
      "next_cursor": null
    },
    "fetched_at": "2026-12-05T03:02:43.617Z",
    "age": 0
  },
  "cached": null,
  "source": null,
  "pagination": {
    "total": null,
    "limit": null,
    "offset": null,
    "count": null,
    "has_more": null,
    "next_cursor": null
  },
  "fetched_at": "2026-11-25T09:30:00.000Z",
  "age": 0
}
```

</details>

### `GET /categories/{category}/products`

Every grocery product in an A101 Kapıda category or subcategory, in the site's own order (by subcategory).

Also returns how the input was resolved, the subcategories with their product counts, and total (the site's full count).

Each successful request uses 5 credits.

An answer is kept up to 6 hours and given again to the same request; `age` (or the `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or `max_age=0` to read the site now.

Methods: `categories_products_by_category` (Python, Ruby) · `categoriesProductsByCategory` (JavaScript/TypeScript, PHP, Java) · `CategoriesProductsByCategory` (Go) · `CategoriesProductsByCategoryAsync` (C#)

Parameters:

- `category` (string, required, in the path): category id (C05), subcategory id (C0502), the slug from the category link (sut-urunleri-kahvaltilik, yogurt) or its Turkish name (Süt Ürünleri, Kahvaltılık). Example: `sut-urunleri-kahvaltilik`.
- `page` (string, optional): page of 50 products, 1 being the first; when given, page, page_size and pages are set. Leave it out to get the whole category.
- `limit` (integer, optional): Rows in one page, 1 to 200 (default 50).
- `offset` (integer, optional): Rows to skip before the page starts (default 0).
- `fields` (string, optional): Row fields to keep in a list answer, comma separated (at most 50). A dot reaches into an object, or into each object of an array (venue.city). A name no row has is a 400 that lists the fields a row has.
- `cursor` (string, optional): pagination.next_cursor of the previous page, sent with the same other params: the next page of the same stored copy of the list, so a walk never skips or repeats a row when the cache refreshes or the site reorders. A cursor for other params is 400 invalid_cursor; a copy that is gone is 410 cursor_expired (start again without cursor).
- `max_age` (integer, optional): Serve a stored answer only when it was read at most this many seconds ago (0 to 86400); older, the site is read again. Without it a stored answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is refresh=true. Any other value is 400 invalid_max_age.

<details>
<summary>Example response</summary>

```json
{
  "data": {
    "category": {
      "input": "sut-urunleri-kahvaltilik",
      "id": "C05",
      "name": "Süt Ürünleri, Kahvaltılık",
      "type": "category"
    },
    "subcategories": [
      {
        "id": "C0502",
        "name": "Süt",
        "count": 26
      }
    ],
    "total": 216,
    "products": [
      {
        "id": "12000244",
        "name": "Birşah Tam Yağlı Süt 1 L",
        "brand": "BİRŞAH",
        "price": 64.5,
        "original_price": 64.5,
        "currency": "TRY",
        "discount_label": null,
        "discount_rate": null,
        "promo_price": null,
        "campaigns": [
          null
        ],
        "in_stock": true,
        "stock": 20,
        "category": "Süt Ürünleri, Kahvaltılık",
        "subcategory": "Süt",
        "subcategory_id": "C0502",
        "image": "https://cdn2.a101.com.tr/dbmk89vnr/CALL/Image/get/dNfRDxuKUY_256x256.png",
        "url": "https://www.a101.com.tr/kapida/sut-urunleri-kahvaltilik/birsah-tam-yagli-sut-1-l_p-12000244"
      }
    ],
    "fetched_at": "2026-12-05T03:02:47.555Z",
    "age": 0
  },
  "cached": null,
  "source": null,
  "pagination": {
    "total": null,
    "limit": null,
    "offset": null,
    "count": null,
    "has_more": null,
    "next_cursor": null
  },
  "fetched_at": "2026-11-25T09:30:00.000Z",
  "age": 0
}
```

</details>

### `GET /products/{id}`

One A101 Kapıda grocery product by its product id.

Price and stock are those of the site's default store for visitors (store_id).

Each successful request uses 5 credits.

An answer is kept up to 6 hours and given again to the same request; `age` (or the `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or `max_age=0` to read the site now.

Methods: `products_by_id` (Python, Ruby) · `productsById` (JavaScript/TypeScript, PHP, Java) · `ProductsById` (Go) · `ProductsByIdAsync` (C#)

Parameters:

- `id` (string, required, in the path): A101 product id, the number after _p- in a product link (e.g. 12003088). Example: `12003088`.
- `max_age` (integer, optional): Serve a stored answer only when it was read at most this many seconds ago (0 to 86400); older, the site is read again. Without it a stored answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is refresh=true. Any other value is 400 invalid_max_age.

<details>
<summary>Example response</summary>

```json
{
  "data": {
    "id": "12003088",
    "name": "Alpro Vegan Badem Sütü 1 L",
    "brand": "ALPRO",
    "price": 125,
    "original_price": 145,
    "currency": "TRY",
    "discount_label": "%14 İNDİRİM",
    "discount_rate": 14,
    "promo_price": null,
    "campaigns": [
      null
    ],
    "in_stock": false,
    "stock": 0,
    "category": "Süt Ürünleri, Kahvaltılık",
    "category_id": "C05",
    "subcategory": "Süt",
    "subcategory_id": "C0502",
    "barcode": "5411188110835",
    "net_weight_g": 1000,
    "unit": "ADT",
    "description": "Alpro Vegan Badem Sütü, vegan alternatif sunarak bitkisel beslenmeyi destekler. Yüksek oranda badem içeriği ile zenginleştirilmiş bu süt, lezzetli tadıyla günlük ihtiyaçlarınızı karşılamak için ideal bir tercihtir.\nGenel Özellikler\nToplam Kapasite: 1 lt\nÜrün Kodu: 12003088\nÜretim Yeri: Belçika\nTeslimat adresinize göre ürünün stok durumu değişebilir. Teslimat adresinizi ekledikten sonra ürün stok durumunu görüntüleyebilirsiniz.\nFiyatlarımız; A101 Ekstra, A101 Kapıda ve mağazalarımızda farklılık gösterebilir, belirtilen ürün fiyatı yalnızca bu satış kanalı için geçerlidir.",
    "image": "https://cdn2.a101.com.tr/dbmk89vnr/CALL/Image/get/9i5XqKwNPl_1024x1024.png",
    "images": [
      "https://cdn2.a101.com.tr/dbmk89vnr/CALL/Image/get/9i5XqKwNPl_1024x1024.png"
    ],
    "url": "https://www.a101.com.tr/kapida/sut-urunleri-kahvaltilik/alpro-vegan-badem-sutu-1-l_p-12003088",
    "store_id": "I916",
    "fetched_at": "2026-12-05T03:03:11.558Z",
    "age": 0
  },
  "cached": null,
  "source": null,
  "fetched_at": "2026-11-25T09:30:00.000Z",
  "age": 0
}
```

</details>

## More

- [A101 API page](https://maviapi.com/apis/a101?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101): live examples and the changelog.
- [OpenAPI document](https://api.maviapi.com/v1/apis/a101/openapi.json) and [Postman collection](https://api.maviapi.com/v1/apis/a101/postman.json).
- [maviapi MCP server](https://maviapi.com/docs#mcp): the same API as tools for Claude, Cursor and other AI agents.
- [All maviapi APIs](https://maviapi.com/apis?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101). Need a website that is not there? [Ask for it](https://maviapi.com/?utm_source=github&utm_medium=readme&utm_campaign=sdk-a101) and get an API for it.

Other unofficial SDKs: [Airbnb](https://github.com/maviapi-sdks/airbnb-unofficial-sdk) · [Amazon Türkiye](https://github.com/maviapi-sdks/amazon-tr-unofficial-sdk) · [Booking.com](https://github.com/maviapi-sdks/booking-unofficial-sdk) · [Brave Search](https://github.com/maviapi-sdks/search-brave-unofficial-sdk) · [Bubilet](https://github.com/maviapi-sdks/bubilet-unofficial-sdk) · [FlightList](https://github.com/maviapi-sdks/flightlist-unofficial-sdk) · [GetYourGuide](https://github.com/maviapi-sdks/getyourguide-unofficial-sdk) · [Google Maps](https://github.com/maviapi-sdks/google-maps-unofficial-sdk) · [Google Search](https://github.com/maviapi-sdks/google-search-unofficial-sdk) · [Hepsiburada](https://github.com/maviapi-sdks/hepsiburada-unofficial-sdk) · [Instagram](https://github.com/maviapi-sdks/instagram-unofficial-sdk) · [Kiwi.com](https://github.com/maviapi-sdks/kiwi-unofficial-sdk) · [Madrid Cultural Agenda](https://github.com/maviapi-sdks/madrid-cultural-agenda-unofficial-sdk) · [MarineTraffic](https://github.com/maviapi-sdks/marinetraffic-unofficial-sdk) · [Speedtest](https://github.com/maviapi-sdks/speedtest-unofficial-sdk) · [Trainline](https://github.com/maviapi-sdks/trainline-unofficial-sdk) · [Trendyol](https://github.com/maviapi-sdks/trendyol-unofficial-sdk) · [Tripadvisor](https://github.com/maviapi-sdks/tripadvisor-unofficial-sdk) · [Yemeksepeti](https://github.com/maviapi-sdks/yemeksepeti-unofficial-sdk) · [YouTube](https://github.com/maviapi-sdks/youtube-unofficial-sdk)

## License

MIT. See [LICENSE](LICENSE).
