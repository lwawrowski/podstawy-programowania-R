# Ankieta na koniec zjazdu 2 (karta wyjścia). Pytania bez "poprawna" to ankieta:
# aplikacja pokazuje tylko rozkład głosów, bez dobrej odpowiedzi i bez wyniku.

quiz <- list(
  tytul = "Zjazd 2: karta wyjścia",
  pytania = list(
    list(
      tekst = "Co dziś było najmniej jasne?",
      opcje = c("potok |> i ogólna składnia", "filter() i warunki", "mutate() i case_when()",
                "summarise() i grupowanie .by", "złączenia (left_join)", "pisanie promptów i sprawdzanie kodu od AI")
    ),
    list(
      tekst = "Jak oceniasz tempo zajęć?",
      opcje = c("za wolno", "w sam raz", "trochę za szybko", "zdecydowanie za szybko")
    ),
    list(
      tekst = "Czy masz już wczytany własny zbiór danych do raportu?",
      opcje = c("tak, i działa", "tak, ale mam problem", "jeszcze nie")
    )
  )
)
