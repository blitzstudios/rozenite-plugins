import type { ElementsSnapshot, Point } from '../shared/protocol';
/** Whether the app took the link, and how it was delivered: `url` and `universal link` on iOS, `intent` on Android. */
export type OpenUrlResult = {
    handled: boolean;
    as: 'url' | 'universal link' | 'intent';
};
export declare const isInputAvailable: () => boolean;
/** Synthetic input through the debug-only InputInjector native module. */
export declare const nativeInput: {
    tap: ({ x, y }: Point) => Promise<void>;
    swipe: (from: Point, to: Point, durationMs: number) => Promise<void>;
    elements: () => Promise<ElementsSnapshot>;
    /** The elements and every view as drawn. */
    elementsAndViews: () => Promise<ElementsSnapshot>;
    /** A hash of the views on screen. */
    fingerprint: () => Promise<string>;
    typeText: (text: string) => Promise<void>;
    longPress: (point: Point, durationMs: number) => Promise<void>;
    deleteBackward: (count: number) => Promise<void>;
    dismissKeyboard: () => Promise<void>;
    openURL: (url: string) => Promise<OpenUrlResult>;
};
