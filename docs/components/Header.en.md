# Header

Header component for user authentication and navigation.

## Usage
```tsx
import { Header } from "../src/stories/Header";
<Header user={{ name: "Jane" }} onLogin={() => {}} />
```

## Props
| Prop              | Type               | Default | Description            |
| ----------------- | ------------------ | ------- | ---------------------- |
| `user`            | `{ name: string }` | -       | User object            |
| `onLogin`         | `() => void`       | -       | Login handler          |
| `onLogout`        | `() => void`       | -       | Logout handler         |
| `onCreateAccount` | `() => void`       | -       | Create account handler |
