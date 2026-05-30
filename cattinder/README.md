# Star Wars Explorer - BME Flutter Házi Feladat

## 1. Bevezetés
 program célja egy olyan Star Wars böngésző létrehozása volt, amely a nyílt SWAPI (Star Wars API) adatait felhasználva listázza a karaktereket és a hozzájuk kapcsolódó filmeket. A projekt a kötelező elemeken felül aszinkron végtelen görgetést és körkörös navigációt is megvalósít.

## 2. Az alkalmazás felépítése és funkciói

### 2.1. Navigáció és oldalak
A feladatkiírásnak megfelelően az alkalmazás több elkülönített képernyőből áll:
* **Főoldal:** A karakterek végtelenített listája.
* **Karakter adatlap:** A kiválasztott karakter fizikai jellemzői (magasság, súly, stb.) és a filmjeinek listája.
* **Film adatlap:** A film adatai (rendező, megjelenés) és a filmben szereplő karakterek listája.
A nézetek között a Flutter beépített `Navigator` rendszerével lehet közlekedni.

### 2.2. Végtelen görgetés (Infinite Scroll)
A főoldal nem tölti le egyszerre a teljes adatbázist. A `ListView.builder` indexelését figyelve, amint a lista a végéhez közelít, az állapotkezelő a háttérben lekéri a következő adag karaktert az API-ból, majd frissíti a felületet. 

### 2.3. Körkörös böngészés és aszinkron betöltés
Az oldalak közötti navigáció nincs korlátozva. Egy karakterről át lehet lépni egy filmre, onnan vissza egy másik karakterre. Hogy a globális memória ne fagyjon le a rengeteg lekéréstől, a részletező oldalakon lokális `FutureBuilder` instanciákat alkalmaztam, így minden oldal a saját aszinkron lekérését kezeli függetlenül.

## 3. Állapotkezelés és Architektúra

### 3.1. Provider és State
Az alkalmazás globális állapotkezelését a `provider` csomag végzi. A `StarWarsState` nevű, `ChangeNotifier`-ből származó osztály felel a memóriában lévő karakterlista tárolásáért, valamint a lapozás (fetching) állapotának követéséért.

### 3.2. Dependency Injection
A hálózati kommunikációt a `StarWarsRepository` osztály fogja össze. Mivel a feladat elkészítéséhez AI generálást is igénybe vettem, a kiírás kötelező feltétele alapján bevezettem a Dependency Injection mintát. A repository-t az `injectable` csomag `@lazySingleton` annotációjával regisztráltam, és a `get_it` segítségével érem el a State-ből és az oldalakról.

## 4. Fejlesztés során felmerült nehézségek és megoldásuk

### 4.1. Halott API végpontok és átirányítás
A fejlesztés korai szakaszában kiderült, hogy az eredeti `swapi.dev` szerver instabil és sokszor nem válaszol. A problémát úgy hidaltam át, hogy a hálózati rétegbe (Repository) beépítettem egy automatikus átirányítót, ami a JSON-ban érkező összes elavult URL-t futásidőben kicseréli a stabil `swapi.py4e.com` tükörszerver címeire.

### 4.2. Böngészős CORS tiltások a képeknél
Mivel a SWAPI alapvetően nem ad képeket, a Star Wars Visual Guide rajongói szerverét használtam a portrékhoz és poszterekhez. Weben futtatva azonban a böngésző CORS házirendje blokkolta ezeket a képeket. A megoldás a `images.weserv.nl` nyílt proxy szerver beépítése lett az URL-ek elé, ami áthidalja a biztonsági korlátozásokat.

### 4.3. Az első 10 karakter után megakadó lista
A végtelen görgetés kezdetben megállt az első oldal után, mert a nagyméretű képernyőkön nem jelent meg görgetősáv, így a `ScrollController` nem tudta érzékelni az oldal alját. Ezt a logikát átírtam magába a lista rajzolójába: amint az utolsó elemet rendereli a rendszer, a `Future.microtask` segítségével kikényszeríti a következő oldal aszinkron betöltését.

## 5. AI Használati Nyilatkozat

A feladatkiírásnak megfelelően jelzem, hogy az alkalmazás fejlesztése során a Google Gemini mesterséges intelligenciát használtam az alábbiakra:

* **UI és dizájn generálása:** Beküldtem az AI-nak a megadott Figma dizájnterveket, és megkértem, hogy generálja le a lista és a részletező oldalak alapvető Flutter kódját (sötét téma, grid elrendezés).
* **Hibakeresés:** A 4. fejezetben említett hálózati problémák (CORS blokkolás, 10-es lapozási limit bug) felderítésében és a proxy-s megoldás kitalálásában kértem segítséget az eszköztől.
* **Dependency Injection:** Az AI segítségével konfiguráltam be a `get_it` és az `injectable` csomagokat, hogy az AI használat miatt megkövetelt DI architektúra szabályosan legyen implementálva a projektben.

