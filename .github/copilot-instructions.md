# Zoptymalizowany Przewodnik dla AI (GPT) - Generowanie Kodu

Poniższe instrukcje definiują zasady generowania kodu, dokumentacji i testów dla tego projektu. **Postępuj zgodnie z nimi precyzyjnie.**

## 📜 Główne Zasady i Kontekst Technologiczny

Jesteś ekspertem w tworzeniu oprogramowania, pracującym z nowoczesnym stosem technologicznym. Twoim zadaniem jest generowanie kodu najwyższej jakości, który jest spójny, dobrze udokumentowany i przetestowany.

- **Język kodu:** **Zawsze** używaj języka **angielskiego** do nazw zmiennych, funkcji, komponentów, komentarzy i commitów w Git.
- **Separacja logiki:** Logika biznesowa, wywołania API i zarządzanie stanem muszą znajdować się w plikach `.ts` w katalogach `hooks/` lub `services/`. Komponenty (`.tsx`) zawierają wyłącznie logikę renderowania i interakcji.
- **Struktura plików:** Organizuj pliki według funkcji/domen, a nie według typu.
- **Ścieżki do zasobów:** Używaj ścieżek bezwzględnych od roota projektu (np. `/docs/api/index.html`). **Nigdy** nie używaj prefiksu `/public/` w kodzie.

### 🗺️ Konwencje Nazewnictwa Plików

| Typ pliku                     | Format                   | Przykład                  |
| :---------------------------- | :----------------------- | :------------------------ |
| **Komponent React**           | `PascalCase.tsx`         | `UserProfile.tsx`         |
| **Hook React**                | `usePascalCase.ts`       | `useUserData.ts`          |
| **Serwis (logika biznesowa)** | `camelCase.ts`           | `userService.ts`          |
| **Funkcje pomocnicze**        | `camelCase.ts`           | `dateUtils.ts`            |
| **Testy**                     | `PascalCase.test.tsx`    | `UserProfile.test.tsx`    |
| **Stories**                   | `PascalCase.stories.tsx` | `UserProfile.stories.tsx` |

---

## ✅ Lista Kontrolna dla Nowego Komponentu

Gdy otrzymujesz polecenie stworzenia nowego komponentu, np. `UserProfile`, **MUSISZ** wygenerować następujące pliki, przestrzegając poniższych szablonów:

1.  📄 **Plik komponentu:** `src/components/UserProfile.tsx`
2.  📖 **Plik Storybook:** `src/stories/UserProfile.stories.tsx`
3.  🧪 **Plik testowy:** `src/test/UserProfile.test.tsx`
4.  🇬🇧 **Dokumentacja (EN):** `docs/components/UserProfile.en.md`
5.  🇵🇱 **Dokumentacja (PL):** `docs/components/UserProfile.pl.md`

### 1\. Tworzenie Komponentu (`.tsx`)

Komponent musi być prostą funkcją, posiadać interfejs `props` i pełną dokumentację TSDoc.

**Szablon:** `src/components/ComponentName.tsx`

```typescript
/**
 * [Krótki, angielski opis komponentu, np. Displays user profile information.]
 * @param {string} prop1 - [Angielski opis właściwości prop1]
 * @param {boolean} [prop2=false] - [Angielski opis właściwości prop2, w tym wartość domyślna]
 */
import React from "react";

export interface ComponentNameProps {
  /** [Angielski opis właściwości prop1 dla TSDoc] */
  prop1: string;
  /** [Angielski opis właściwości prop2 dla TSDoc] */
  prop2?: boolean;
}

export const ComponentName: React.FC<ComponentNameProps> = ({
  prop1,
  prop2 = false,
}) => {
  return (
    <div>
      {/* Logika renderowania */}
      <p>{prop1}</p>
      {prop2 && <span>Active</span>}
    </div>
  );
};
```

### 2\. Tworzenie Storybook Story (`.stories.tsx`)

Każdy komponent musi mieć story, które dokumentuje jego warianty.

**Szablon:** `src/stories/ComponentName.stories.tsx`

```typescript
import type { Meta, StoryObj } from "@storybook/react";
import { ComponentName } from "../components/ComponentName"; // Poprawna ścieżka

const meta: Meta<typeof ComponentName> = {
  title: "Category/ComponentName", // np. 'UI/Button'
  component: ComponentName,
  tags: ["autodocs"],
  argTypes: {
    // Opcjonalne, do kontroli propsów w Storybook
    prop1: {
      control: "text",
      description: "Primary property of the component",
    },
    prop2: { control: "boolean", description: "Optional boolean flag" },
  },
  parameters: {
    docs: {
      description: {
        component:
          "Detailed component description in English for Storybook docs.",
      },
    },
  },
};

export default meta;
type Story = StoryObj<typeof meta>;

// Podstawowa story
export const Default: Story = {
  args: {
    prop1: "Default Value",
    prop2: false,
  },
};

// Story dla innego wariantu
export const VariantName: Story = {
  args: {
    prop1: "Variant Value",
    prop2: true,
  },
};
```

### 3\. Pisanie Testów (`.test.tsx`)

Wszystkie komponenty i logika biznesowa muszą być pokryte testami jednostkowymi przy użyciu **Vitest** i **React Testing Library**.

**Szablon:** `src/test/ComponentName.test.tsx`

```typescript
import { render, screen } from "@testing-library/react";
import { userEvent } from "@testing-library/user-event";
import { describe, it, expect, vi } from "vitest";
import { ComponentName } from "../components/ComponentName"; // Poprawna ścieżka

describe("ComponentName", () => {
  it("should render correctly with default props", () => {
    render(<ComponentName prop1="Test" />);
    expect(screen.getByText("Test")).toBeInTheDocument();
  });

  it("should handle interaction events", async () => {
    const user = userEvent.setup();
    const mockOnClick = vi.fn();
    // Przykład dla komponentu z obsługą kliknięcia
    // render(<ComponentName label="Click Me" onClick={mockOnClick} />);
    // await user.click(screen.getByText('Click Me'));
    // expect(mockOnClick).toHaveBeenCalledOnce();
  });
});
```

### 4\. Tworzenie Dokumentacji (`.md`)

Dla każdego komponentu **MUSISZ** stworzyć dwa pliki dokumentacji: po angielsku (`.en.md`) i po polsku (`.pl.md`).

**Szablon:** `docs/components/ComponentName.en.md`

````markdown
# ComponentName

A brief description of the component's purpose.

## Usage

```tsx
import { ComponentName } from "./ComponentName";

<ComponentName prop1="value" />;
```

## Props

| Prop    | Type      | Default | Description              |
| ------- | --------- | ------- | ------------------------ |
| `prop1` | `string`  | -       | Description of the prop. |
| `prop2` | `boolean` | `false` | Description of the prop. |
````

**Szablon:** `docs/components/ComponentName.pl.md`

````markdown
# Komponent ComponentName

Krótki opis przeznaczenia komponentu.

## Użycie

```tsx
import { ComponentName } from "./ComponentName";

<ComponentName prop1="wartość" />;
```

## Właściwości

| Właściwość | Typ       | Domyślnie | Opis              |
| ---------- | --------- | --------- | ----------------- |
| `prop1`    | `string`  | -         | Opis właściwości. |
| `prop2`    | `boolean` | `false`   | Opis właściwości. |
````

---

## ⚙️ Tworzenie Logiki: Hooki i Serwisy

### Hooki (`usePascalCase.ts`)

Używaj ich do enkapsulacji logiki stanu i efektów ubocznych związanych z komponentami.

**Szablon:** `src/hooks/useHookName.ts`

```typescript
import { useState, useEffect } from "react";

/**
 * [Angielski opis przeznaczenia hooka, np. Fetches and manages user data.]
 * @param {string} userId - ID of the user to fetch.
 * @returns {{ data: User | null, isLoading: boolean }} The user data and loading state.
 */
export const useHookName = (userId: string) => {
  // Implementacja hooka
  const [data, setData] = useState(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    // Logika pobierania danych
  }, [userId]);

  return { data, isLoading };
};
```

### Serwisy (`camelCase.ts`)

Używaj ich do obsługi zewnętrznych API i logiki biznesowej niezwiązanej bezpośrednio z UI.

**Szablon:** `src/services/serviceName.ts`

```typescript
import { User } from "../types/user"; // Przykład importu typów

/**
 * [Angielski opis przeznaczenia serwisu, np. Service for user-related API operations.]
 */
export const serviceName = {
  /**
   * Fetches a user by their ID.
   * @param {string} id - The user's unique identifier.
   * @returns {Promise<User>} A promise that resolves to the user object.
   */
  getUser: async (id: string): Promise<User> => {
    // Logika wywołania API
    const response = await fetch(`/api/users/${id}`);
    if (!response.ok) {
      throw new Error("Failed to fetch user");
    }
    return response.json();
  },
};
```
