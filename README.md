# StudyGrind 1.0 — natywna aplikacja na iPhone'a

Polski interfejs, iOS 17+, SwiftUI + Swift Charts, bez zewnętrznych bibliotek, bez serwera i bez konta.

## Funkcje
- Stoper bez limitu, pauza i wznowienie, zapis z tematem i liczbą zadań.
- Matematyka, polski, angielski; ręczne dodawanie wcześniejszych sesji.
- Kalendarz miesięczny, sumy dzienne, znaczniki przedmiotów, edycja i usuwanie sesji.
- Statystyki tygodniowe i miesięczne, dzienny cel, seria dni, odliczanie do egzaminu.
- Lokalna historia, eksport i import JSON oraz eksport CSV.
- Ciemny motyw z limonkowym akcentem i autorska ikona.

## Kompilacja
Otwórz zakładkę [Actions](https://github.com/HermanL79/StudyGrind/actions). Oba workflow uruchamiają się przy pushu na main i można je uruchomić ręcznie (Run workflow). Po sukcesie otwórz podsumowanie i pobierz odpowiedni artefakt z sekcji Artifacts. Nie ma potrzeby instalować Gita ani posiadać Maca.

### iPhone
1. Pobierz StudyGrind-IPA i rozpakuj ZIP. W środku znajduje się niepodpisany StudyGrind.ipa.
2. Pobierz Sideloadly z https://sideloadly.io/ i zainstaluj wymagane przez niego komponenty.
3. Podłącz iPhone'a, wybierz IPA, urządzenie i konto Apple, podpisz i zainstaluj. Jeśli wymagane, włącz tryb deweloperski i zaufaj własnemu profilowi.
4. Darmowy podpis zwykle wygasa po 7 dniach. Odśwież go z tym samym identyfikatorem i kontem. Nie udostępniaj nikomu hasła ani kodów 2FA.

### Test na Windowsie
1. Pobierz StudyGrind-Simulator z Actions i rozpakuj zewnętrzny ZIP.
2. Wgraj wewnętrzny StudyGrind-Simulator.zip do https://appetize.io/ (nie rozpakowuj go).
3. Wybierz dostępny model iPhone'a i iOS 17 lub nowszy. Sprawdź aktualne limity i ceny usługi. Nie przesyłaj prywatnych danych do symulatora chmurowego.
4. Dokumentacja: https://docs.appetize.io/platform/app-management/uploading-apps/ios

## Mac
Zainstaluj Xcode i XcodeGen, uruchom xcodegen generate i otwórz StudyGrind.xcodeproj. Skonfiguruj Signing & Capabilities przed instalacją na własnym urządzeniu.

## Dane i ograniczenia
Stoper zapisuje znaczniki czasu, a pauza nie jest wliczana. Zmiana zegara może wpłynąć na wynik. Sesja przechodząca przez północ jest przypisana do dnia rozpoczęcia. Ręczne sesje mogą się nakładać. Przed aktualizacją lub usunięciem aplikacji wykonaj eksport JSON. Brak synchronizacji iCloud, Live Activities i powiadomień. Nie umieszczaj prywatnych kopii historii w publicznym repozytorium.

## Weryfikacja
Modele i testy logiki sprawdzono na Linuxie. Pełny build iOS oraz wygląd i działanie na urządzeniu wymagają weryfikacji. Workflow IPA uruchamia testy Swift przed budowaniem. Przy błędzie kompilacji sprawdź log kroku Build.

## Inspiracje
- https://github.com/mayasarena/Study-Tracker
- https://github.com/AlbertoBarrago/Timelog
- https://github.com/jonasgunklach/FreeHabits
- https://github.com/sisirathck/plothour
- https://github.com/yonaskolb/XcodeGen
