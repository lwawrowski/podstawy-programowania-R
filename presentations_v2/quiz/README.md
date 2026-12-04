# Quizy i ankiety na żywo (aplikacja Shiny)

Prosty zamiennik Kahoota napisany w R: słuchacze odpowiadają w przeglądarce (telefon albo komputer), a prowadzący pokazuje zbiorcze wyniki do omówienia.

**Jeden adres na cały kurs.** Wszystkie quizy i ankiety są w folderze `quizy/`. Prowadzący przyciskiem **Zmień quiz** wybiera, który jest teraz aktywny, a słuchacze zawsze wchodzą pod ten sam adres (warto go dodać do zakładek albo materiałów kursu).

- **bez punktów za szybkość i bez rankingu**: każdy widzi tylko swój wynik
- prowadzący decyduje, kiedy pokazać pytanie, kiedy odsłonić wyniki i kiedy przejść dalej
- odpowiedź można zmienić, dopóki wyniki nie są odsłonięte
- na końcu podsumowanie: odsetek dobrych odpowiedzi na każde pytanie, słabe pytania podświetlone
- wyniki można pobrać jako CSV
- anonimowo: żadnych loginów ani imion
- oprócz quizów także **ankiety** (pytania bez dobrej odpowiedzi), np. karta wyjścia

## Pliki

- `app.R` – aplikacja (pakiet `shiny`, nic więcej)
- `quizy/` – jeden plik `.R` na quiz albo ankietę. Format i sposób dodawania nowych: `quizy/README.md`
  - `zjazd1_powtorka.R` – 10 pytań ze zjazdu 1 (na początek zjazdu 2)
  - `zjazd2_czasowniki.R` – który czasownik dplyr? (10 pytań, w środku bloku A)
  - `zjazd2_karta_wyjscia.R` – ankieta na koniec zjazdu (3 pytania)

**Nowy quiz na kolejny zjazd:** dodaj plik do `quizy/` (np. `zjazd3_wykresy.R`) i opublikuj aplikację ponownie. Adres się nie zmienia.

## Adresy

| Kto | Adres |
|---|---|
| słuchacze | `https://<adres-aplikacji>/` |
| prowadzący | `https://<adres-aplikacji>/?prowadzacy=cdv` |

Hasło prowadzącego ustawiasz zmienną środowiskową `QUIZ_HASLO` (bez niej hasło to `cdv`). Zmień je, bo adres z hasłem daje sterowanie quizem.

## Test na własnym komputerze

```r
install.packages("shiny")
shiny::runApp("quiz")
```

Otwórz dwie karty przeglądarki: zwykły adres (słuchacz) i ten sam z `?prowadzacy=cdv` (prowadzący).
Lokalnie quiz widzą tylko osoby w tej samej sieci, więc na zajęcia zdalne trzeba go opublikować.

## Publikacja (bezpłatnie)

**Posit Connect Cloud** ([connect.posit.cloud](https://connect.posit.cloud)), darmowy plan: do 5 aplikacji.

1. Załóż konto (można zalogować się kontem GitHub lub Google).
2. W RStudio otwórz `app.R` i kliknij niebieski przycisk **Publish** → **Posit Connect Cloud**. Opublikuj cały folder `quiz` (z podfolderem `quizy`).
   Alternatywa: wrzuć folder na GitHub i w Connect Cloud wybierz **Publish → Shiny → z repozytorium**.
3. W ustawieniach aplikacji dodaj zmienną (secret) `QUIZ_HASLO` z własnym hasłem.
4. Wpisz adres aplikacji na slajdzie „Quiz” w `zjazd2_przetwarzanie.qmd` (w miejsce `[ADRES-QUIZU]`) i wygeneruj prezentację ponownie.

Wciąż działa też **shinyapps.io** (plan darmowy: 5 aplikacji, 25 godzin aktywności miesięcznie), ale Posit przenosi go do Connect Cloud (automatyczna migracja od początku 2027), więc nowe aplikacje lepiej publikować od razu w Connect Cloud.

## Przed zajęciami

1. Wejdź na adres prowadzącego, kliknij **Zmień quiz**, wybierz quiz na dziś i kliknij **Od nowa** (czyści odpowiedzi z testów tylko w tym quizie).
2. Aplikacja na darmowym planie „usypia” po bezczynności. Otwórz ją kilka minut przed zajęciami, żeby pierwsze wejście słuchaczy było szybkie.
3. Link dla słuchaczy wklej na czat spotkania. Udostępniaj ekran z widokiem prowadzącego.

## Przebieg na zajęciach

1. **Zacznij** → słuchacze widzą pytanie 1, Ty widzisz liczbę odpowiedzi (bez rozkładu, żeby nie sugerować).
2. **Pokaż wyniki** → rozkład odpowiedzi, poprawna na zielono i krótkie wyjaśnienie. Słuchacze widzą, czy odpowiedzieli dobrze. W ankiecie jest tylko rozkład głosów.
3. Gdy zdania są podzielone: poproś kogoś o uzasadnienie wyboru, potem wyjaśnij.
4. **Następne ▶** … po ostatnim pytaniu **Podsumowanie**.
5. Kolejny quiz w trakcie zajęć: **Zmień quiz** → wybierz → **Zacznij**. Odpowiedzi poprzedniego zostają zapisane.
6. W podsumowaniu wróć do pytań podświetlonych na pomarańczowo (mniej niż 60% dobrych odpowiedzi).

## Jak to działa technicznie

Stan quizu (bieżące pytanie, faza) i odpowiedzi są zapisywane w plikach tymczasowych na serwerze, a każda karta słuchacza sprawdza je co 0,7 s.
Dzięki temu wszyscy widzą to samo, nawet gdy serwer obsługuje słuchaczy w kilku procesach R.
Po restarcie aplikacji (np. gdy uśpi się po zajęciach) odpowiedzi znikają, więc wyniki do zachowania pobierz przyciskiem **CSV**.
Przeglądarka słuchacza pamięta jego identyfikator, więc po odświeżeniu strony jego odpowiedzi nie przepadają.

Sprawdzone lokalnie (R 4.3, shiny 1.8) z widokiem prowadzącego i trzema słuchaczami, łącznie ze zmianą quizu, ankietą i czyszczeniem jednego quizu.
