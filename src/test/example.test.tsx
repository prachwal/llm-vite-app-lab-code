import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';

type HelloProps = {
    readonly name: string;
};

function Hello({ name }: HelloProps) {
    return <div>Hello, {name}!</div>;
}

describe('Hello component', () => {
    it('renders with name', () => {
        render(<Hello name="World" />);
        expect(screen.getByText('Hello, World!')).toBeInTheDocument();
    });
});
