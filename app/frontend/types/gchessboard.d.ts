import type { HTMLAttributes } from 'react'

declare module 'react' {
  namespace JSX {
    interface IntrinsicElements {
      'g-chess-board': HTMLAttributes<HTMLElement> & { fen?: string; interactive?: boolean }
    }

  }
}
