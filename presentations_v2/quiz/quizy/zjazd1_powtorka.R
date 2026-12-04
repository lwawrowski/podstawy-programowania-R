# Quiz: powtórka ze zjazdu 1 (na początek zjazdu 2).
# Format pliku opisuje quizy/README.md.

quiz <- list(
  tytul = "Zjazd 1: powtórka",
  pytania = list(
  list(
    tekst = "Co zwróci R?",
    kod = "x <- c(4, 8, NA)\nmean(x)",
    opcje = c("6", "NA", "błąd", "4"),
    poprawna = 2,
    wyjasnienie = "Jeden brak danych sprawia, że średnia jest nieznana. mean(x, na.rm = TRUE) da 6."
  ),
  list(
    tekst = "Co zwróci R?",
    kod = "typeof(c(1, \"2\", 3))",
    opcje = c("double", "character", "integer", "błąd"),
    poprawna = 2,
    wyjasnienie = "Wektor ma jeden typ. Jeden tekst zamienia wszystkie elementy na tekst: \"1\", \"2\", \"3\"."
  ),
  list(
    tekst = "Która nazwa obiektu spowoduje błąd?",
    opcje = c("dane_2025", "daneKlientow", "2025_dane", "wynik.koncowy"),
    poprawna = 3,
    wyjasnienie = "Nazwa obiektu nie może zaczynać się od cyfry. Pozostałe są poprawne."
  ),
  list(
    tekst = "Co zwróci R?",
    kod = "wektor <- c(10, 20, 30, 40)\nwektor[c(1, 3)]",
    opcje = c("10 30", "10 20 30", "20 40", "błąd"),
    poprawna = 1,
    wyjasnienie = "W nawiasie kwadratowym podajemy numery elementów: pierwszy i trzeci."
  ),
  list(
    tekst = "Co zwróci R?",
    kod = "sum(c(5, 12, 7, 3) > 4)",
    opcje = c("24", "3", "TRUE", "4"),
    poprawna = 2,
    wyjasnienie = "Porównanie daje TRUE TRUE TRUE FALSE. TRUE liczy się jako 1, więc suma to liczba elementów większych od 4."
  ),
  list(
    tekst = "Ramka df ma kolumny plec, wzrost, wydatki. Co wybiera to polecenie?",
    kod = "df[2, \"wzrost\"]",
    opcje = c("drugi wiersz, kolumnę wzrost", "drugą kolumnę, wszystkie wiersze",
              "całą kolumnę wzrost", "błąd"),
    poprawna = 1,
    wyjasnienie = "Zapis df[wiersze, kolumny]: najpierw wiersz, po przecinku kolumna. Wynik to jedna komórka."
  ),
  list(
    tekst = "Tak wyglądają pierwsze linie pliku dane.csv. Którą funkcją go wczytasz?",
    kod = "wiek;plec;dochod\n34;k;4500,50\n51;m;3980,00",
    opcje = c("read.csv()", "read.csv2()", "read.delim()", "read.csv(header = FALSE)"),
    poprawna = 2,
    wyjasnienie = "Średnik oddziela kolumny, a przecinek jest separatorem dziesiętnym. Typowy CSV z polskiego Excela."
  ),
  list(
    tekst = "Co najpewniej spowodowało ten komunikat?",
    kod = "Error: object 'Wiek' not found",
    opcje = c("brak pakietu", "zła ścieżka do pliku",
              "literówka lub wielkość liter w nazwie obiektu", "niedomknięty nawias"),
    poprawna = 3,
    wyjasnienie = "R rozróżnia wielkość liter: wiek to nie Wiek. Albo nie uruchomiono linii, która tworzy obiekt."
  ),
  list(
    tekst = "W konsoli zamiast > widzisz znak +. Co to oznacza?",
    kod = "> mean(c(2, 4, 6)\n+",
    opcje = c("R czeka na dokończenie polecenia", "wynik jest dodatni",
              "R dodał liczby", "R się zawiesił i trzeba go zrestartować"),
    poprawna = 1,
    wyjasnienie = "Brakuje nawiasu zamykającego. Dopisz ) albo naciśnij Esc i popraw polecenie w skrypcie."
  ),
  list(
    tekst = "Co oblicza ten kod?",
    kod = "mean(iris$Petal.Length[iris$Species == \"virginica\"])",
    opcje = c("średnią długość płatka kwiatów z gatunku virginica",
              "średnią długość płatka wszystkich kwiatów",
              "liczbę kwiatów z gatunku virginica", "błąd"),
    poprawna = 1,
    wyjasnienie = "iris$Petal.Length to kolumna, a [iris$Species == \"virginica\"] zostawia tylko wiersze tego gatunku. Wynik: 5.552."
  )
)
)
