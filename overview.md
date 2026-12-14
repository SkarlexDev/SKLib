# SKLib

SKLib is a standalone World of Warcraft addon that provides shared UI theme, frame builders, and formatting utilities for Skarlex addons.

## Structure

- `SKLib.toc` declares addon metadata and load order.
- `SKLib.lua` initializes the shared `SKLib` namespace.
- `Libs/` loads the shared Ace3, LibStub, CallbackHandler, LibDataBroker, and LibDBIcon libraries.
- `Core/Theme.lua` defines fonts, typography, spacing, and the shared color palette.
- `Core/UI/` provides frame, font, backdrop, button, toggle, slider, color-picker, and reusable scroll-bar builders.
- `Core/Utilities.lua` provides number, money, and WoW color-text formatters.
- `Media/Fonts/` contains the interface font and license.
- `Media/Textures/Logo.tga` contains the addon logo used by the addon list.

## API

- `SKLib.Theme` exposes `fonts`, `typography`, `spacing`, `colors`, and `textColors`.
- `SKLib.UI` provides `FrameBuilder`, `FontBuilder`, `CreateFont`, `CreateBackdropFrame`, `ButtonBuilder`, `ToggleBuilder`, `SliderRowBuilder`, `ColorPickerRowBuilder`, `SliderBuilder`, and `ScrollbarBuilder`.
- `ScrollbarBuilder({ scrollFrame = frame })` creates a themed vertical scrollbar with proportional thumb sizing, drag and track paging, and mouse-wheel scrolling. Call the returned scrollbar's `Update()` after changing the scroll child's size. Options include `parent`, `width`, `offset`, `trackColor`, `thumbColor`, `thumbHoverColor`, and alpha settings.
- `SKLib.Util` provides `ColorText`, `FormatNumber`, `FormatGoldAmount`, and `FormatMoney`.

Consumers must declare `SKLib` as a required addon dependency. Shared Ace3 and minimap libraries are available through `LibStub`; access the SKLib UI and utility API through `_G.SKLib`.
