# Quiz: który czasownik dplyr? (zjazd 2, po slajdach o filter/select/mutate/arrange/summarise)

opcje <- c("filter()", "select()", "mutate()", "summarise()", "arrange()")

zadanie <- function(tekst, poprawna, wyjasnienie) {
  list(tekst = tekst, opcje = opcje, poprawna = match(poprawna, opcje), wyjasnienie = wyjasnienie)
}

quiz <- list(
  tytul = "Zjazd 2: który czasownik?",
  pytania = list(
    zadanie("Chcę zobaczyć tylko klientów z hipoteką.", "filter()",
            "Wybieramy wiersze spełniające warunek: filter(hipoteka == \"tak\")."),
    zadanie("Chcę zostawić tylko kolumny wiek i saldo.", "select()",
            "Wybieramy kolumny: select(wiek, saldo)."),
    zadanie("Chcę dodać kolumnę z saldem w tysiącach zł.", "mutate()",
            "Nowa kolumna liczona z istniejących: mutate(saldo_tys = saldo / 1000)."),
    zadanie("Chcę policzyć średnie saldo w każdej grupie wykształcenia.", "summarise()",
            "Podsumowanie w grupach: summarise(srednie_saldo = mean(saldo), .by = wykszt)."),
    zadanie("Chcę ułożyć klientów od najstarszego.", "arrange()",
            "Sortowanie malejąco: arrange(desc(wiek))."),
    zadanie("Chcę klientów w wieku 30–40 lat.", "filter()",
            "Warunek na wiersze: filter(wiek >= 30, wiek <= 40)."),
    zadanie("Chcę kolumnę grupa_wiekowa z wartościami „do 40” i „40+”.", "mutate()",
            "Nowa kolumna: mutate(grupa_wiekowa = if_else(wiek < 40, \"do 40\", \"40+\"))."),
    zadanie("Chcę wiedzieć, ilu jest klientów w każdym stanie cywilnym.", "summarise()",
            "Liczebności w grupach: summarise(n = n(), .by = stan_cywil) albo krócej count(stan_cywil)."),
    zadanie("Chcę usunąć kolumnę kontakt.", "select()",
            "Minus przed nazwą usuwa kolumnę: select(-kontakt)."),
    zadanie("Chcę posortować grupy od najwyższego średniego salda.", "arrange()",
            "Po summarise(): arrange(desc(srednie_saldo)).")
  )
)
