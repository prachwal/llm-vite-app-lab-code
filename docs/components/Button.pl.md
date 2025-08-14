# Komponent Button

Główny przycisk do akcji użytkownika.

## Użycie
```tsx
import { Button } from "../src/stories/Button";
<Button label="Kliknij mnie" />
```

## Właściwości
| Właściwość        | Typ          | Domyślnie | Opis                          |
| ----------------- | ------------ | --------- | ----------------------------- |
| `primary`         | `boolean`    | `false`   | Czy to główny przycisk akcji? |
| `backgroundColor` | `string`     | -         | Kolor tła przycisku           |
| `size`            | `'small'     | 'medium'  | 'large'`                      | `'medium'` | Rozmiar przycisku |
| `label`           | `string`     | -         | Tekst przycisku               |
| `onClick`         | `() => void` | -         | Obsługa kliknięcia            |
