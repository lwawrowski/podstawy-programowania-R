# Quizy i ankiety na żywo (Podstawy programowania w R)
# ------------------------------------------------------------------
# Słuchacze:   https://<adres-aplikacji>/
# Prowadzący:  https://<adres-aplikacji>/?prowadzacy=HASLO
#
# Hasło ustawiasz zmienną środowiskową QUIZ_HASLO (domyślnie "cdv").
# Quizy są w folderze quizy/ (jeden plik .R = jeden quiz albo ankieta,
# format opisuje quizy/README.md). Prowadzący wybiera aktywny quiz,
# słuchacze zawsze wchodzą pod ten sam adres i widzą to, co jest włączone.
# Bez punktów na czas i bez rankingu: każdy widzi tylko swój wynik,
# a prowadzący widzi zbiorcze wyniki do omówienia.
#
# Uruchomienie lokalne (test): shiny::runApp("quiz")
# Wtedy otwórz dwie karty: zwykłą i z ?prowadzacy=cdv na końcu adresu.
# ------------------------------------------------------------------

library(shiny)

HASLO   <- Sys.getenv("QUIZ_HASLO", "cdv")
KATALOG <- Sys.getenv("QUIZ_KATALOG", file.path(dirname(tempdir()), "quiz_cdv"))
dir.create(KATALOG, showWarnings = FALSE, recursive = TRUE)
PLIK_STAN <- file.path(KATALOG, "stan.rds")
PLIK_ODP  <- file.path(KATALOG, "odpowiedzi.csv")
LITERY <- c("A", "B", "C", "D", "E", "F")

# ---------------- quizy z folderu quizy/ ----------------
wczytaj_quizy <- function() {
  pliki <- sort(list.files("quizy", pattern = "\\.R$", full.names = TRUE))
  q <- lapply(pliki, function(f) {
    e <- new.env()
    source(f, local = e, encoding = "UTF-8")
    e$quiz
  })
  names(q) <- tools::file_path_sans_ext(basename(pliki))
  Filter(function(x) !is.null(x) && length(x$pytania) > 0, q)
}
QUIZY <- wczytaj_quizy()
if (length(QUIZY) == 0) stop("Brak quizów w folderze quizy/")

ankieta <- function(p) is.null(p$poprawna)

# Stan trzymamy w plikach, żeby wszyscy słuchacze (także obsługiwani
# przez różne procesy R na serwerze) widzieli to samo pytanie.
# faza: "start" -> "pytanie" (głosowanie) -> "wyniki" -> ... -> "koniec"
nowa_sesja <- function() format(Sys.time(), "%Y%m%d%H%M%OS3")
stan_poczatkowy <- function(quiz = names(QUIZY)[1]) list(quiz = quiz, nr = 1, faza = "start", sesja = nowa_sesja())

czytaj_stan <- function() {
  s <- if (file.exists(PLIK_STAN)) tryCatch(readRDS(PLIK_STAN), error = function(e) NULL) else NULL
  if (is.null(s) || is.null(s$quiz) || !(s$quiz %in% names(QUIZY))) s <- stan_poczatkowy()
  s$nr <- min(s$nr, length(QUIZY[[s$quiz]]$pytania))
  s
}

zapisz_stan <- function(s) {
  tmp <- tempfile(tmpdir = KATALOG, fileext = ".rds")
  saveRDS(s, tmp)
  file.rename(tmp, PLIK_STAN)  # zamiana pliku jest atomowa
}

KOLUMNY <- c("quiz", "uczestnik", "nr", "odp", "czas")
czytaj_odp_wszystkie <- function() {
  pusta <- data.frame(quiz = character(), uczestnik = character(), nr = integer(), odp = integer(), czas = character())
  if (!file.exists(PLIK_ODP)) return(pusta)
  tryCatch(
    read.csv(PLIK_ODP, header = FALSE, col.names = KOLUMNY,
             colClasses = c("character", "character", "integer", "integer", "character")),
    error = function(e) pusta)
}
czytaj_odp <- function() {
  d <- czytaj_odp_wszystkie()
  # liczy się ostatnia odpowiedź uczestnika na dane pytanie
  d[!duplicated(d[, c("quiz", "uczestnik", "nr")], fromLast = TRUE), ]
}

if (!file.exists(PLIK_STAN)) zapisz_stan(stan_poczatkowy())

# ---------------- wygląd ----------------
css <- "
:root { --granat:#1E252D; --fiolet:#A699FC; --koral:#FB7153; --ziel:#66C981; --szary:#B7BFCB; --tlo:#F5F6F7; }
body { font-family: Arial, sans-serif; background: var(--tlo); color: var(--granat); }
.container-fluid { max-width: 980px; }
.naglowek { background: var(--granat); color: white; padding: 14px 22px; border-radius: 0 0 14px 14px; margin-bottom: 22px; display:flex; justify-content:space-between; align-items:center; gap: 12px; }
.naglowek b { color: var(--fiolet); }
.karta { background: white; border-radius: 14px; padding: 22px 26px; box-shadow: 0 2px 10px rgba(30,37,45,.08); margin-bottom: 18px; }
.nrpyt { color: #6b7380; font-size: 15px; margin-bottom: 6px; }
.tresc { font-size: 26px; font-weight: bold; line-height: 1.25; }
.prow .tresc { font-size: 34px; }
pre.kod { background: var(--granat); color: #fff; border: 0; border-radius: 10px; font-size: 20px; padding: 14px 18px; margin-top: 14px; white-space: pre-wrap; }
.prow pre.kod { font-size: 26px; }
.opcja { display:block; width:100%; text-align:left; font-size: 21px; padding: 14px 18px; margin: 10px 0; border-radius: 12px;
         border: 2px solid var(--szary); background: white; color: var(--granat); cursor:pointer; }
.opcja:hover { border-color: var(--fiolet); }
.opcja.wybrana { border-color: var(--fiolet); background: #EEEBFF; font-weight: bold; }
.opcja.dobra { border-color: var(--ziel); background: #E6F7EB; }
.opcja.zla { border-color: var(--koral); background: #FFECE7; }
.opcja[disabled] { cursor: default; }
.litera { display:inline-block; width: 34px; height: 34px; line-height: 34px; text-align:center; border-radius: 50%; background: var(--granat); color: white; margin-right: 12px; font-weight: bold; }
.info { font-size: 18px; color: #4a5260; margin-top: 10px; }
.wyjasn { background: #F0EEFF; border-left: 6px solid var(--fiolet); padding: 12px 16px; border-radius: 8px; font-size: 19px; margin-top: 14px; }
.duzy { font-size: 30px; text-align:center; padding: 40px 10px; }
.pasek { margin: 10px 0; font-size: 22px; }
.pasek .etyk { display:flex; justify-content:space-between; margin-bottom: 4px; }
.pasek .tor { background: #E9ECF0; border-radius: 8px; height: 34px; overflow:hidden; }
.pasek .wyp { background: var(--szary); height: 100%; border-radius: 8px; transition: width .4s; }
.pasek.ank .wyp { background: var(--fiolet); }
.pasek.dobra .wyp { background: var(--ziel); }
.pasek.dobra .etyk { font-weight: bold; }
.sterowanie { display:flex; flex-wrap:wrap; gap: 8px; align-items:center; }
.sterowanie .btn { font-size: 16px; border-radius: 10px; }
.btn-cdv { background: var(--fiolet); color: var(--granat); border: 0; font-weight: bold; }
.btn-cdv:hover { background: #8f80f5; color: var(--granat); }
.licznik { font-size: 26px; font-weight: bold; color: var(--granat); }
.znaczek { display:inline-block; background:#EEEBFF; color:var(--granat); border-radius:6px; padding:2px 8px; font-size:14px; font-weight:bold; margin-left:8px; vertical-align: middle; }
table.podsum { width:100%; font-size: 19px; border-collapse: collapse; }
table.podsum td, table.podsum th { padding: 8px 6px; border-bottom: 1px solid #E3E6EA; vertical-align: middle; }
table.podsum .mini { background:#E9ECF0; border-radius:6px; height: 18px; width: 220px; overflow:hidden; }
table.podsum .mini div { height:100%; background: var(--ziel); }
table.podsum tr.slabo td { background: #FFF3EF; }
.modal-body .radio label { font-size: 18px; }
"

js <- "
$(document).on('shiny:connected', function() {
  var id = null;
  try { id = localStorage.getItem('quiz_cdv_id'); } catch (e) {}
  if (!id) {
    id = Math.random().toString(36).slice(2, 10);
    try { localStorage.setItem('quiz_cdv_id', id); } catch (e) {}
  }
  Shiny.setInputValue('uczestnik', id);
});
function wybierz(q, nr, k) { Shiny.setInputValue('wybor', {q: q, nr: nr, k: k, t: Date.now()}, {priority: 'event'}); }
"

ui <- fluidPage(
  title = "Quiz · Podstawy programowania w R",
  tags$head(
    tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
    tags$style(HTML(css)),
    tags$script(HTML(js))
  ),
  uiOutput("strona")
)

# ---------------- elementy ----------------
pokaz_pytanie <- function(quiz, nr) {
  pyt <- QUIZY[[quiz]]$pytania
  p <- pyt[[nr]]
  tagList(
    div(class = "nrpyt", sprintf("Pytanie %d z %d", nr, length(pyt)), if (ankieta(p)) span(class = "znaczek", "ankieta")),
    div(class = "tresc", p$tekst),
    if (!is.null(p$kod)) tags$pre(class = "kod", p$kod)
  )
}

paski <- function(quiz, nr, odp) {
  p <- QUIZY[[quiz]]$pytania[[nr]]
  d <- odp[odp$quiz == quiz & odp$nr == nr, ]
  n <- nrow(d)
  tagList(lapply(seq_along(p$opcje), function(k) {
    ile <- sum(d$odp == k)
    proc <- if (n > 0) round(100 * ile / n) else 0
    dobra <- !ankieta(p) && k == p$poprawna
    div(class = paste("pasek", if (dobra) "dobra", if (ankieta(p)) "ank"),
      div(class = "etyk",
        span(paste0(LITERY[k], ". ", p$opcje[k], if (dobra) "  ✓")),
        span(sprintf("%d (%d%%)", ile, proc))),
      div(class = "tor", div(class = "wyp", style = sprintf("width:%d%%", proc))))
  }))
}

podsumowanie <- function(quiz, odp) {
  pyt <- QUIZY[[quiz]]$pytania
  wiersze <- lapply(seq_along(pyt), function(nr) {
    p <- pyt[[nr]]
    d <- odp[odp$quiz == quiz & odp$nr == nr, ]
    n <- nrow(d)
    opis_pyt <- tags$td(p$tekst, if (!is.null(p$kod)) tags$code(strsplit(p$kod, "\n")[[1]][1]))
    if (ankieta(p)) {
      naj <- if (n > 0) { t <- tabulate(d$odp, length(p$opcje)); k <- which.max(t)
        sprintf("najczęściej: %s (%d%%)", p$opcje[k], round(100 * t[k] / n)) } else "–"
      return(tags$tr(tags$td(nr), opis_pyt, tags$td(n), tags$td(colspan = 2, naj)))
    }
    proc <- if (n > 0) round(100 * mean(d$odp == p$poprawna)) else NA
    tags$tr(class = if (!is.na(proc) && proc < 60) "slabo",
      tags$td(nr), opis_pyt, tags$td(n),
      tags$td(if (is.na(proc)) "–" else div(class = "mini", div(style = sprintf("width:%d%%", proc)))),
      tags$td(if (is.na(proc)) "–" else paste0(proc, "%")))
  })
  tagList(
    tags$table(class = "podsum",
      tags$tr(tags$th("#"), tags$th("Pytanie"), tags$th("Odp."), tags$th(""), tags$th("Wynik")),
      wiersze),
    if (!all(vapply(pyt, ankieta, logical(1))))
      div(class = "info", "Na pomarańczowo pytania, na które dobrze odpowiedziało mniej niż 60% osób. Od nich warto zacząć omówienie.")
  )
}

# ---------------- serwer ----------------
server <- function(input, output, session) {
  prowadzacy <- reactive({
    q <- parseQueryString(session$clientData$url_search)
    identical(q$prowadzacy, HASLO)
  })

  stan <- reactivePoll(700, session, checkFunc = czytaj_stan, valueFunc = czytaj_stan)
  odp  <- reactivePoll(700, session,
    checkFunc = function() { fi <- file.info(PLIK_ODP); paste(fi$size, fi$mtime) },
    valueFunc = czytaj_odp)

  # własne odpowiedzi słuchacza: nazwy "quiz|nr" -> numer odpowiedzi
  moje <- reactiveVal(integer())
  klucz <- function(q, nr) paste(q, nr, sep = "|")
  czysty_id <- function() gsub("[^a-z0-9]", "", input$uczestnik)

  # po kliknięciu "Od nowa" czyścimy też zapamiętane odpowiedzi w przeglądarce
  ostatnia_sesja <- NULL
  observe({
    s <- stan()$sesja
    if (!is.null(ostatnia_sesja) && !identical(s, ostatnia_sesja)) {
      o <- isolate(czytaj_odp()); o <- o[o$uczestnik == isolate(czysty_id()), ]
      moje(setNames(o$odp, klucz(o$quiz, o$nr)))
    }
    ostatnia_sesja <<- s
  })

  # po odświeżeniu strony odtwarzamy wcześniejsze odpowiedzi tego uczestnika
  observeEvent(input$uczestnik, {
    o <- czytaj_odp()
    o <- o[o$uczestnik == czysty_id(), ]
    moje(setNames(o$odp, klucz(o$quiz, o$nr)))
  }, once = TRUE)

  observeEvent(input$wybor, {
    w <- input$wybor
    s <- stan()
    req(!prowadzacy(), !is.null(input$uczestnik), s$faza == "pytanie", identical(w$q, s$quiz), w$nr == s$nr,
        w$k %in% seq_along(QUIZY[[s$quiz]]$pytania[[s$nr]]$opcje))
    cat(sprintf("%s,%s,%d,%d,%s\n", s$quiz, czysty_id(), as.integer(w$nr), as.integer(w$k), format(Sys.time(), "%H:%M:%S")),
        file = PLIK_ODP, append = TRUE)
    m <- moje(); m[klucz(s$quiz, w$nr)] <- as.integer(w$k); moje(m)
  })

  # ---- sterowanie (tylko prowadzący) ----
  ustaw <- function(nr, faza) {
    req(prowadzacy())
    s <- czytaj_stan(); s$nr <- max(1, min(length(QUIZY[[s$quiz]]$pytania), nr)); s$faza <- faza; zapisz_stan(s)
  }
  observeEvent(input$start,   ustaw(1, "pytanie"))
  observeEvent(input$pokaz,   ustaw(stan()$nr, "wyniki"))
  observeEvent(input$wroc,    ustaw(stan()$nr, "pytanie"))
  observeEvent(input$dalej,   {
    s <- stan()
    if (s$nr < length(QUIZY[[s$quiz]]$pytania)) ustaw(s$nr + 1, "pytanie") else ustaw(s$nr, "koniec")
  })
  observeEvent(input$wstecz,  ustaw(stan()$nr - 1, "wyniki"))
  observeEvent(input$koniec,  ustaw(stan()$nr, "koniec"))

  observeEvent(input$zmien, {
    req(prowadzacy())
    o <- odp()
    nazwy <- vapply(names(QUIZY), function(id) {
      n_os <- length(unique(o$uczestnik[o$quiz == id]))
      sprintf("%s (%d pyt.%s)", QUIZY[[id]]$tytul, length(QUIZY[[id]]$pytania),
              if (n_os > 0) sprintf(", odpowiedzi od %d os.", n_os) else "")
    }, character(1))
    showModal(modalDialog(title = "Który quiz włączyć?",
      radioButtons("nowy_quiz", NULL, choiceNames = unname(nazwy), choiceValues = names(QUIZY), selected = stan()$quiz),
      div(class = "info", "Odpowiedzi innych quizów zostają zapisane, więc można do nich wrócić."),
      footer = tagList(modalButton("Anuluj"), actionButton("wlacz_quiz", "Włącz", class = "btn-cdv"))))
  })
  observeEvent(input$wlacz_quiz, {
    req(prowadzacy(), input$nowy_quiz %in% names(QUIZY))
    s <- czytaj_stan(); s$quiz <- input$nowy_quiz; s$nr <- 1; s$faza <- "start"; zapisz_stan(s)
    removeModal()
  })

  observeEvent(input$reset, {
    req(prowadzacy())
    showModal(modalDialog(title = "Zacząć ten quiz od nowa?",
      sprintf("Odpowiedzi z quizu „%s” zostaną usunięte. Pozostałe quizy zostają bez zmian.", QUIZY[[stan()$quiz]]$tytul),
      footer = tagList(modalButton("Anuluj"), actionButton("reset_ok", "Usuń i zacznij od nowa", class = "btn-danger"))))
  })
  observeEvent(input$reset_ok, {
    req(prowadzacy())
    s <- czytaj_stan()
    d <- czytaj_odp_wszystkie()
    d <- d[d$quiz != s$quiz, ]
    tmp <- tempfile(tmpdir = KATALOG, fileext = ".csv")
    write.table(d, tmp, sep = ",", row.names = FALSE, col.names = FALSE, quote = FALSE)
    file.rename(tmp, PLIK_ODP)
    zapisz_stan(stan_poczatkowy(s$quiz))
    removeModal()
  })

  output$pobierz <- downloadHandler(
    filename = function() paste0("quiz_", stan()$quiz, "_", format(Sys.Date()), ".csv"),
    content = function(f) {
      q <- stan()$quiz
      d <- odp(); d <- d[d$quiz == q, ]
      pyt <- QUIZY[[q]]$pytania
      d$pytanie <- vapply(d$nr, function(i) pyt[[i]]$tekst, character(1))
      d$odpowiedz <- mapply(function(i, k) pyt[[i]]$opcje[k], d$nr, d$odp)
      d$poprawna <- vapply(seq_len(nrow(d)), function(j) {
        p <- pyt[[d$nr[j]]]; if (ankieta(p)) NA else d$odp[j] == p$poprawna }, logical(1))
      write.csv(d, f, row.names = FALSE, fileEncoding = "UTF-8")
    })

  # ---- widok prowadzącego ----
  widok_prowadzacego <- function() {
    s <- stan(); o <- odp()
    q <- s$quiz; pyt <- QUIZY[[q]]$pytania; N <- length(pyt)
    n_teraz <- sum(o$quiz == q & o$nr == s$nr)
    n_osob <- length(unique(o$uczestnik[o$quiz == q]))
    przyciski <- switch(s$faza,
      start   = list(actionButton("start", "▶ Zacznij", class = "btn-cdv btn-lg")),
      pytanie = list(actionButton("wstecz", "◀"), actionButton("pokaz", "Pokaż wyniki", class = "btn-cdv btn-lg"),
                     actionButton("dalej", if (s$nr < N) "Następne ▶" else "Podsumowanie ▶")),
      wyniki  = list(actionButton("wstecz", "◀"), actionButton("wroc", "Ukryj wyniki"),
                     actionButton("dalej", if (s$nr < N) "Następne ▶" else "Podsumowanie ▶", class = "btn-cdv btn-lg")),
      koniec  = list(actionButton("wroc", "◀ Wróć do pytania")))
    tagList(
      div(class = "karta sterowanie",
        przyciski,
        span(style = "flex:1"),
        actionButton("zmien", "Zmień quiz"),
        if (s$faza %in% c("pytanie", "wyniki")) actionButton("koniec", "Podsumowanie"),
        downloadButton("pobierz", "CSV"),
        actionButton("reset", "Od nowa")),
      div(class = "karta prow",
        switch(s$faza,
          start = div(class = "duzy",
            p(tags$b(QUIZY[[q]]$tytul)),
            p(style = "font-size:20px", "Słuchacze wchodzą na adres tej strony bez dopisku ", tags$code("?prowadzacy=..."), "."),
            p(style = "font-size:20px", sprintf("%d pytań. Bez punktów za szybkość, każdy widzi tylko swój wynik.", N)),
            if (n_osob > 0) p(class = "licznik", sprintf("Ten quiz ma już odpowiedzi od %d osób.", n_osob))),
          pytanie = tagList(pokaz_pytanie(q, s$nr),
            div(style = "margin-top:18px", lapply(seq_along(pyt[[s$nr]]$opcje), function(k)
              div(class = "pasek", div(class = "etyk", span(paste0(LITERY[k], ". ", pyt[[s$nr]]$opcje[[k]])))))),
            div(class = "licznik", style = "margin-top:14px", sprintf("Odpowiedzi: %d", n_teraz))),
          wyniki = tagList(pokaz_pytanie(q, s$nr), div(style = "margin-top:18px", paski(q, s$nr, o)),
            if (!is.null(pyt[[s$nr]]$wyjasnienie)) div(class = "wyjasn", pyt[[s$nr]]$wyjasnienie),
            div(class = "info", sprintf("Odpowiedzi: %d", n_teraz))),
          koniec = tagList(h2(paste("Podsumowanie:", QUIZY[[q]]$tytul)), podsumowanie(q, o))
        ))
    )
  }

  # ---- widok słuchacza ----
  widok_sluchacza <- function() {
    s <- stan(); m <- moje()
    q <- s$quiz; pyt <- QUIZY[[q]]$pytania
    if (s$faza == "start") return(div(class = "karta duzy", p(QUIZY[[q]]$tytul), p("Zaraz zaczynamy."),
      p(style = "font-size:20px", "Zostaw tę kartę otwartą. Pytania pojawią się same.")))
    if (s$faza == "koniec") {
      quizowe <- which(!vapply(pyt, ankieta, logical(1)))
      dobre <- sum(vapply(quizowe, function(i) {
        k <- m[klucz(q, i)]; !is.na(k) && k == pyt[[i]]$poprawna }, logical(1)))
      return(div(class = "karta duzy", p("Koniec. Dziękuję!"),
        if (length(quizowe) > 0) tagList(
          p(class = "licznik", sprintf("Twój wynik: %d / %d", dobre, length(quizowe))),
          p(style = "font-size:20px", "Wynik widzisz tylko Ty. Teraz omawiamy pytania razem."))))
    }
    p <- pyt[[s$nr]]
    moja <- m[klucz(q, s$nr)]
    odsloniete <- s$faza == "wyniki"
    opcje <- lapply(seq_along(p$opcje), function(k) {
      klasa <- "opcja"
      if (!is.na(moja) && moja == k) klasa <- paste(klasa, "wybrana")
      if (odsloniete && !ankieta(p) && k == p$poprawna) klasa <- paste(klasa, "dobra")
      if (odsloniete && !ankieta(p) && !is.na(moja) && moja == k && k != p$poprawna) klasa <- paste(klasa, "zla")
      tags$button(class = klasa, disabled = if (odsloniete) NA,
        onclick = if (!odsloniete) sprintf("wybierz('%s', %d, %d)", q, s$nr, k),
        span(class = "litera", LITERY[k]), p$opcje[k])
    })
    komunikat <- if (odsloniete) {
      tagList(
        div(class = "info",
          if (is.na(moja)) "Nie udzielono odpowiedzi." else
          if (ankieta(p)) "Dziękuję za głos. Wyniki widać na ekranie prowadzącego." else
          if (moja == p$poprawna) "Dobrze!" else "Tym razem nie. Zobacz wyjaśnienie."),
        if (!is.null(p$wyjasnienie)) div(class = "wyjasn", p$wyjasnienie))
    } else if (is.na(moja)) {
      div(class = "info", "Wybierz odpowiedź.")
    } else {
      div(class = "info", "Zapisano. Możesz zmienić odpowiedź, dopóki prowadzący nie pokaże wyników.")
    }
    div(class = "karta", pokaz_pytanie(q, s$nr), opcje, komunikat)
  }

  output$strona <- renderUI({
    s <- stan()
    tagList(
      div(class = "naglowek",
        span(HTML(paste0("Quiz · <b>", htmltools::htmlEscape(QUIZY[[s$quiz]]$tytul), "</b>"))),
        span(if (prowadzacy()) "widok prowadzącego" else "")),
      if (prowadzacy()) widok_prowadzacego() else widok_sluchacza()
    )
  })
}

shinyApp(ui, server)
