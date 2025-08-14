/**
 * @fileoverview Przykładowe testy komponentu Hello.
 */

import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';

/**
 * Typ propsów komponentu Hello.
 */
type HelloProps = {
    readonly name: string;
};

/**
 * Komponent Hello wyświetla powitanie z podaną nazwą.
 * @param name Imię do wyświetlenia
 */
function Hello({ name }: HelloProps) {
    return <div>Hello, {name}!</div>;
}

describe('Hello component', () => {
    it('renders with name', () => {
        render(<Hello name="World" />);
        expect(screen.getByText('Hello, World!')).toBeInTheDocument();
    });
});
