# Button

Main button for user actions.

## Usage
```tsx
import { Button } from "../src/stories/Button";
<Button label="Click me" />
```

## Props
| Prop              | Type         | Default  | Description                     |
| ----------------- | ------------ | -------- | ------------------------------- |
| `primary`         | `boolean`    | `false`  | Is this the main action button? |
| `backgroundColor` | `string`     | -        | Background color of the button  |
| `size`            | `'small'     | 'medium' | 'large'`                        | `'medium'` | Button size |
| `label`           | `string`     | -        | Button text                     |
| `onClick`         | `() => void` | -        | Click handler                   |
