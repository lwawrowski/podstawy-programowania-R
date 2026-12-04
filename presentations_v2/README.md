# Prezentacje v2 – Podstawy programowania w R

Interaktywne prezentacje Quarto (revealjs) w kolorach Collegium Da Vinci. Jeden plik `.qmd` na zjazd.

| Plik | Zjazd |
|---|---|
| `00_organizacja.qmd` | 0. Organizacja zajęć (dawne 00_wstep): prowadzący, cel kursu, program 4 zjazdów, narzędzia, praca między zjazdami, zasady AI |
| `01_wprowadzenie.qmd` | 1. Wprowadzenie do R, typy danych, zbiór iris i wczytywanie plików funkcjami wbudowanymi (dawne 01_wprowadzenie + 02_typy_danych, bez slajdów o interfejsie) |
| `02_przetwarzanie.qmd` | 2. Przetwarzanie danych z tidyverse: quiz ze zjazdu 1, teoria dplyr na zbiorze `bank` przeplatana zadaniami na zbiorze `filmy`, złączenia, blok AI o pisaniu promptów (wersja z 4.12.2026; poprzednia próbka w `_archiwum/`) |
| `02_prompty.qmd` | 2. Ściągawka dla słuchaczy: jak pisać prompty do generowania kodu w R (zwykła strona HTML, nie slajdy) |
| `quiz/` | Quizy i ankiety na żywo w Shiny: jeden adres na cały kurs, prowadzący wybiera aktywny quiz. Quizy w `quiz/quizy/` (zjazd 1: powtórka, zjazd 2: który czasownik?, zjazd 2: karta wyjścia). Instrukcja: `quiz/README.md` |

## Jak wygenerować

W tym folderze (terminal RStudio lub Positron):

```
quarto render                          # wszystkie prezentacje
quarto render 01_wprowadzenie.qmd  # jedna
```

Wystarczy Quarto, R ani pakiety nie są potrzebne (brak wykonywanych chunków `{r}`).
Wynik to jeden plik `.html` na zjazd, który działa po otwarciu w przeglądarce.

Folder ma własny `_quarto.yml`, więc renderuje się niezależnie od podręcznika w folderze nadrzędnym.
Wspólne ustawienia (motyw, czcionka, rozmiar slajdów) są w `_quarto.yml`.

## Wspólne zasoby (`assets/`)

- `widgets.css` – kolory CDV (zmienne `--cdv-*` na początku pliku) i wygląd widgetów
- `widgets.js` – widgety (czysty JavaScript)
- `widgets-include.html` – dołącza `widgets.js`
- `cdv_logo.png`, `cdv_tytul.png` – logo i grafika slajdu tytułowego z szablonu CDV 2026
- `iris_kwiat.svg`, `iris_wykres.png` – schemat kwiatu i wykres punktowy zbioru iris (zjazd 1)

## Dane (`data/`)

- `iris_pl.csv` – zbiór iris „po polsku” (średnik, przecinek dziesiętny, polskie nazwy kolumn) do ćwiczenia z `read.csv2()` na zjeździe 1
- `bank.xlsx`, `bank_opis.pdf` – klienci banku i kampania lokat (45 211 wierszy), przykłady na slajdach zjazdu 2. Wczytywać z `guess_max = 50000`, bo kolumny `kontakt` i `wynik_poprz` są puste w pierwszych 1000 wierszach
- `zawody.csv` – słownik kodów kolumny `praca` z `bank` (przykład `left_join()`)
- `filmy.csv` – 2 961 filmów (tytuł, gatunek, reżyser, rok, czas, budżet, przychód, głosy, ocena IMDb), zadania na zjeździe 2. Powstał z `movies.csv` z podręcznika: polskie nazwy kolumn, kodowanie UTF-8
- `gatunki.csv` – słownik gatunków ang. → pol. do zadania ze złączeniami. Celowo brakuje w nim gatunków Musical, Thriller i Western, a jest War, którego nie ma w filmach (ćwiczenie z `anti_join()`)

## Widgety ogólne (do użycia na dowolnym slajdzie)

**Quiz** – pytania w JSON wewnątrz bloku HTML:

````
```{=html}
<div class="w-quiz" data-widget="quiz"><script type="application/json">
{"button": "Losuj pytanie",
 "options": ["A", "B", "C"],
 "items": [ {"code": "1 / 0", "answer": "A", "why": "wyjaśnienie"},
            {"q": "pytanie tekstowe", "options": ["X", "Y"], "answer": "Y", "why": "..."} ]}
</script></div>
```
````

Opcje: `options` wspólne dla wszystkich pytań albo osobno w pytaniu, `"vertical": true` układa odpowiedzi pionowo.

**Minutnik** – `<div class="w-timer" data-widget="timer" data-minutes="5"></div>`

**Pokaż odpowiedź** – `<button class="w-btn" data-reveal-target="id">Pokaż</button>` i blok `::: {#id .w-hidden}`.

## Widgety specjalne (po id, raz w prezentacji)

| id | Zjazd | Co robi |
|---|---|---|
| `logbuilder` | 1 | argumenty funkcji na przykładzie `log()` |
| `vecindex` | 1 | indeksowanie wektora `month.name` |
| `dfexplorer` | 1 | indeksowanie ramki danych z podświetlaniem komórek |
| `pipeline` | 2 | budowniczy potoku dplyr |
| `verbquiz` | 2 | który czasownik dplyr? |
| `parsons` | 2 | układanie potoku |
| `bughunt` | 2 | znajdź błąd |
| `joins` | 2 | złączenia tabel |
| `aihunt` | 2 | polowanie na błędy AI |
| `webr` | 2 | R w przeglądarce (webR, wymaga internetu) |
