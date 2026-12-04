# Quizy i ankiety

Każdy plik `.R` w tym folderze to jeden quiz albo ankieta. Aplikacja wczytuje je przy starcie, ułożone alfabetycznie po nazwie pliku,
więc nazwy zaczynamy od numeru zjazdu (`zjazd3_...`). Prowadzący wybiera aktywny quiz przyciskiem **Zmień quiz**, słuchacze zawsze wchodzą pod ten sam adres.

Żeby dodać quiz na kolejny zjazd: skopiuj jeden z plików, zmień nazwę i treść, opublikuj aplikację ponownie.

## Format pliku

```r
quiz <- list(
  tytul = "Zjazd 3: wykresy",
  pytania = list(
    list(
      tekst = "Co zwróci R?",               # treść pytania
      kod = "mean(c(1, NA))",                # opcjonalnie: kod pod pytaniem, "\n" to nowa linia
      opcje = c("1", "NA", "błąd"),          # 2 do 6 odpowiedzi
      poprawna = 2,                          # numer dobrej odpowiedzi; bez tego pola pytanie jest ankietą
      wyjasnienie = "Jeden brak danych..."   # opcjonalnie: pokazuje się po odsłonięciu wyników
    )
  )
)
```

Pytanie bez `poprawna` to **ankieta**: po odsłonięciu widać tylko rozkład głosów, bez dobrej odpowiedzi i bez wyniku.
W jednym pliku można mieszać pytania z quizu i ankiety.
