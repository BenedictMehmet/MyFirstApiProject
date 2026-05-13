# Projektauftrag: Books API mit ASP.NET Core Web API

## 1. Projektbeschreibung

In diesem Projekt entwickelt ihr ein eigenes Backend mit **ASP.NET Core Web API**. Das Backend soll eine kleine Buchverwaltung bereitstellen. Benutzerinnen und Benutzer sollen sich registrieren und anmelden koennen. Danach sollen sie Buecher erfassen, anzeigen, bearbeiten und loeschen koennen.

Das Projekt ist nur ein **Backend-Projekt**. Es wird in **Visual Studio** erstellt mit:

> ASP.NET Core Web-API

Als fachliches Thema verwenden wir nicht mehr Tasker oder Aufgaben, sondern **Buecher**.

Ein Buch soll mindestens folgende Felder besitzen:

| Feld | Beschreibung | Beispiel |
| --- | --- | --- |
| Id | Eindeutige ID des Buches | 1 |
| Title | Titel des Buches | Clean Code |
| Author | Autorin oder Autor | Robert C. Martin |
| ISBN | ISBN-Nummer | 9780132350884 |
| CreatedAt | Erstellungsdatum | 2026-05-20 |

Ziel ist eine REST API, die ueber Swagger getestet werden kann.

Moegliche Endpoints:

| HTTP-Methode | Route | Zweck |
| --- | --- | --- |
| GET | `/api/books` | Alle Buecher anzeigen |
| GET | `/api/books/{id}` | Ein bestimmtes Buch anzeigen |
| POST | `/api/books` | Neues Buch erfassen |
| PUT | `/api/books/{id}` | Buch bearbeiten |
| DELETE | `/api/books/{id}` | Buch loeschen |

Zusaetzlich soll das Projekt ASP.NET Core Identity verwenden. Das bedeutet: Die API soll Benutzerverwaltung unterstuetzen, zum Beispiel Registrierung und Login.

## 2. Voraussetzungen

Ihr braucht:

- Visual Studio
- .NET SDK
- PostgreSQL oder eine andere passende lokale Datenbankumgebung, je nach Unterrichtsvorgabe
- Grundkenntnisse in C#
- Grundkenntnisse zu Klassen, Properties, Controllern und HTTP-Methoden
- Grundidee von REST APIs
- Grundidee von Entity Framework Core

Beim Erstellen des Projekts:

1. Neues Projekt erstellen
2. Vorlage **ASP.NET Core Web-API** auswaehlen
3. Projekt sinnvoll benennen, zum Beispiel `BooksApi`
4. Swagger/OpenAPI aktiviert lassen
5. Projekt starten und pruefen, ob Swagger im Browser sichtbar ist

## 3. NuGet Packages

Installiert die benoetigten Packages ueber den NuGet Package Manager in Visual Studio.

Benoetigte Packages:

- `Microsoft.AspNetCore.Identity.EntityFrameworkCore`
- `Microsoft.EntityFrameworkCore.Tools`
- `Microsoft.VisualStudio.Web.CodeGeneration.Design`
- `Microsoft.VisualStudio.Web.CodeGeneration.EntityFrameworkCore`
- `Npgsql`
- `Npgsql.EntityFrameworkCore.PostgreSQL`
- `Swashbuckle.AspNetCore`

Hinweis: `Swashbuckle.AspNetCore` ist bei vielen Web-API-Projekten bereits installiert. Falls Swagger nicht funktioniert, prueft trotzdem, ob dieses Package vorhanden ist.

## 4. Tipps fuer Datenbank und Connection String

Damit Entity Framework Core eine Datenbank erstellen und verwenden kann, braucht das Projekt einen **Connection String**.

Ein Connection String steht normalerweise in der Datei `appsettings.json`.

Beispiel:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Port=5432;Database=BooksApiDb;Username=postgres;Password=dein_passwort"
  }
}
```

Wichtig:

- `Host` ist meistens `localhost`
- `Port` ist bei PostgreSQL meistens `5432`
- `Database` ist der Name eurer Datenbank
- `Username` ist euer Datenbank-Benutzer
- `Password` ist euer Datenbank-Passwort

Der Connection String soll danach in `Program.cs` verwendet werden.

Beispiel:

```csharp
builder.Services.AddDbContext<ApplicationDbContext>(options =>
{
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection"));
});
```

Fuer Identity braucht ihr einen `ApplicationDbContext`, der von `IdentityDbContext` erbt.

Beispiel:

```csharp
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using BooksApi.Models;

namespace BooksApi.Data;

public class ApplicationDbContext : IdentityDbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<Book> Books { get; set; }
}
```

Eine einfache `Book`-Klasse koennte so aussehen:

```csharp
namespace BooksApi.Models;

public class Book
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Author { get; set; } = string.Empty;
    public string ISBN { get; set; } = string.Empty;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
```

Nachdem Model, DbContext und Connection String vorbereitet sind, erstellt ihr die Datenbank mit Migrationen.

In Visual Studio:

1. **Tools**
2. **NuGet Package Manager**
3. **Package Manager Console**

Befehle:

```powershell
Add-Migration 001-Init
Update-Database
```

Falls spaeter weitere Felder dazukommen, braucht ihr eine neue Migration.

Beispiel:

```powershell
Add-Migration 002-AddBookFields
Update-Database
```

## 5. ASP.NET Core Identity

Das Projekt soll ASP.NET Core Identity verwenden. Identity stellt Funktionen fuer Benutzerverwaltung bereit.

Typische Funktionen:

- Benutzer registrieren
- Benutzer einloggen
- Benutzer authentifizieren
- Geschuetzte Endpoints verwenden

In `Program.cs` braucht ihr ungefaehr folgende Bausteine:

```csharp
builder.Services.AddIdentityApiEndpoints<IdentityUser>()
    .AddEntityFrameworkStores<ApplicationDbContext>();

builder.Services.AddAuthorization();
```

Und bei den Endpoints:

```csharp
app.MapIdentityApi<IdentityUser>();
app.UseAuthorization();
```

Hinweis: Achtet darauf, dass die passenden `using`-Anweisungen vorhanden sind, zum Beispiel:

```csharp
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
```

## 6. Agiles Vorgehen

Wir verbinden das Backend-Projekt mit einem agilen Vorgehen.

Ihr arbeitet in kurzen Sprints. Ein Sprint dauert jeweils eine Woche. Jeden Mittwoch findet ein **Sprint Planning** statt. Dort plant ihr, welche Product-Backlog-Eintraege ihr in der kommenden Woche umsetzen wollt.

Wichtige Begriffe:

| Begriff | Bedeutung |
| --- | --- |
| Product Backlog | Liste aller Anforderungen fuer das Projekt |
| Sprint | Kurzer Arbeitszeitraum, hier jeweils eine Woche |
| Sprint Planning | Planung, welche Aufgaben im Sprint erledigt werden |
| Sprint Goal | Ziel des Sprints in einem Satz |
| Sprint Backlog | Ausgewaehlte Aufgaben fuer den aktuellen Sprint |
| Review | Kurze Praesentation des Ergebnisses |
| Retrospektive | Kurzer Rueckblick: Was lief gut, was verbessern wir? |

Fuer jedes Sprint Planning gebt ihr ab:

- Sprint-Ziel
- Ausgewaehlte Product-Backlog-Items
- Konkrete technische Aufgaben
- Wer arbeitet woran
- Erwartetes Ergebnis bis zum naechsten Mittwoch
- Risiken oder offene Fragen

Sprint-Planning-Termine:

| Datum | Sprint | Zeitraum | Erwartetes Ergebnis |
| --- | --- | --- | --- |
| 20.05.2026 | Sprint 1 | 20.05.2026 bis 26.05.2026 | Projektgrundlage, Packages, Datenbank, Identity vorbereitet |
| 27.05.2026 | Sprint 2 | 27.05.2026 bis 02.06.2026 | Book Model, DbContext, Migration und erste CRUD Endpoints |
| 03.06.2026 | Sprint 3 | 03.06.2026 bis 09.06.2026 | API fertigstellen, testen, Swagger pruefen, Fehler beheben |

## 7. Product Backlog

| Prioritaet | User Story | Akzeptanzkriterien |
| --- | --- | --- |
| 1 | Als Benutzer moechte ich ein ASP.NET Core Web-API-Projekt erstellen, damit ich eine Backend-Grundlage habe. | Projekt startet ohne Fehler. Swagger ist erreichbar. |
| 2 | Als Entwickler moechte ich die benoetigten NuGet Packages installieren, damit EF Core, PostgreSQL und Identity funktionieren. | Alle benoetigten Packages sind installiert. Projekt kompiliert. |
| 3 | Als Entwickler moechte ich einen Connection String einrichten, damit die API mit der Datenbank verbunden werden kann. | `appsettings.json` enthaelt einen gueltigen Connection String. |
| 4 | Als Entwickler moechte ich einen `ApplicationDbContext` erstellen, damit Entity Framework Core mit der Datenbank arbeiten kann. | DbContext ist registriert und verwendet Identity. |
| 5 | Als Benutzer moechte ich mich registrieren koennen, damit ich einen Account fuer die API habe. | Identity Endpoints sind vorhanden und ueber Swagger testbar. |
| 6 | Als Benutzer moechte ich mich einloggen koennen, damit ich authentifizierte Funktionen verwenden kann. | Login funktioniert und liefert ein brauchbares Ergebnis fuer die Authentifizierung. |
| 7 | Als Benutzer moechte ich ein Buch erfassen koennen, damit neue Buecher gespeichert werden. | `POST /api/books` speichert ein Buch in der Datenbank. |
| 8 | Als Benutzer moechte ich alle Buecher anzeigen koennen, damit ich eine Uebersicht habe. | `GET /api/books` liefert eine Liste aller Buecher. |
| 9 | Als Benutzer moechte ich ein einzelnes Buch anzeigen koennen, damit ich Details sehe. | `GET /api/books/{id}` liefert ein Buch oder `404 Not Found`. |
| 10 | Als Benutzer moechte ich ein Buch bearbeiten koennen, damit ich Fehler korrigieren kann. | `PUT /api/books/{id}` aktualisiert Titel, Autor oder ISBN. |
| 11 | Als Benutzer moechte ich ein Buch loeschen koennen, damit ich falsche Eintraege entfernen kann. | `DELETE /api/books/{id}` entfernt das Buch oder liefert `404 Not Found`. |
| 12 | Als Entwickler moechte ich Migrationen erstellen, damit die Datenbank automatisch erzeugt wird. | `Add-Migration 001-Init` und `Update-Database` wurden erfolgreich ausgefuehrt. |
| 13 | Als Benutzer moechte ich sinnvolle Fehlermeldungen erhalten, damit ich Fehler leichter verstehe. | Ungueltige oder fehlende Daten werden nicht einfach still akzeptiert. |
| 14 | Als Entwickler moechte ich Swagger sauber verwenden, damit die API einfach getestet werden kann. | Alle Book Endpoints sind in Swagger sichtbar und testbar. |
| 15 | Als Team moechten wir unsere Arbeit pro Sprint planen, damit wir strukturiert arbeiten. | Jede Woche wird ein Sprint Planning mit Ziel, Aufgaben und Verantwortlichkeiten abgegeben. |

## 8. Vorschlag fuer Sprint Planning

### Sprint 1 - 20.05.2026 bis 26.05.2026

Sprint-Ziel:

> Das Projekt ist erstellt, startet erfolgreich und ist technisch fuer Datenbank und Identity vorbereitet.

Moegliche Aufgaben:

- ASP.NET Core Web-API-Projekt erstellen
- Swagger starten und pruefen
- NuGet Packages installieren
- PostgreSQL Connection String eintragen
- `ApplicationDbContext` erstellen
- Identity im Projekt registrieren
- Erste Migration vorbereiten

Ergebnis am Ende:

- Projekt kompiliert
- Swagger ist erreichbar
- Datenbankverbindung ist vorbereitet
- Identity-Grundlage ist vorhanden

### Sprint 2 - 27.05.2026 bis 02.06.2026

Sprint-Ziel:

> Die Buchverwaltung funktioniert technisch mit Datenbank und ersten CRUD Endpoints.

Moegliche Aufgaben:

- `Book` Model erstellen
- `DbSet<Book>` im DbContext ergaenzen
- Migration erstellen
- Datenbank mit `Update-Database` erzeugen
- `BooksController` erstellen
- `GET`, `POST`, `PUT` und `DELETE` Endpoints umsetzen
- API mit Swagger testen

Ergebnis am Ende:

- Buecher koennen gespeichert werden
- Buecher koennen angezeigt werden
- Buecher koennen bearbeitet und geloescht werden

### Sprint 3 - 03.06.2026 bis 09.06.2026

Sprint-Ziel:

> Die API wird fertiggestellt, getestet und fuer eine kurze Praesentation vorbereitet.

Moegliche Aufgaben:

- Identity Registrierung und Login testen
- Optional Book Endpoints mit `[Authorize]` schuetzen
- Fehlerfaelle testen, zum Beispiel falsche ID oder leere Felder
- Swagger pruefen
- Code aufraeumen
- Kurze technische Dokumentation schreiben
- Ergebnis im Team vorstellen

Ergebnis am Ende:

- API ist funktionsfaehig
- Swagger zeigt alle wichtigen Endpoints
- Datenbank funktioniert
- Team kann erklaeren, wie das Backend aufgebaut ist

## 9. Abgabe pro Woche

Jede Gruppe gibt am Mittwoch ihr Sprint Planning ab.

Die Abgabe soll enthalten:

- Teamname
- Sprintnummer
- Datum
- Sprint-Ziel
- Ausgewaehlte Product-Backlog-Items
- Aufgabenliste
- Verantwortlichkeiten
- Kurzer Plan fuer Tests
- Offene Fragen oder Risiken

Kurze Vorlage:

```text
Team:
Sprint:
Datum:

Sprint-Ziel:

Ausgewaehlte Product-Backlog-Items:

Aufgaben:

Verantwortlichkeiten:

Tests:

Offene Fragen / Risiken:
```

## 10. Erwartetes Endergebnis

Am Ende soll jedes Team ein lauffaehiges ASP.NET Core Web-API-Backend haben.

Das Backend soll:

- ASP.NET Core Identity verwenden
- Eine PostgreSQL-Datenbank verwenden
- Migrationen mit Entity Framework Core nutzen
- Buecher speichern koennen
- Buecher anzeigen, bearbeiten und loeschen koennen
- Ueber Swagger testbar sein
- Einen nachvollziehbaren agilen Arbeitsprozess zeigen

