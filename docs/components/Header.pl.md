# Komponent Header

Nagłówek aplikacji do obsługi logowania i nawigacji.

## Użycie
```tsx
import { Header } from "../src/stories/Header";
<Header user={{ name: "Jan" }} onLogin={() => {}} />
```

## Właściwości
| Właściwość        | Typ                | Domyślnie | Opis                     |
| ----------------- | ------------------ | --------- | ------------------------ |
| `user`            | `{ name: string }` | -         | Obiekt użytkownika       |
| `onLogin`         | `() => void`       | -         | Obsługa logowania        |
| `onLogout`        | `() => void`       | -         | Obsługa wylogowania      |
| `onCreateAccount` | `() => void`       | -         | Obsługa zakładania konta |
