* **`lottie` and `animate_do`:** Subtle animations, status transitions, and entrance/feedback effects—used intentionally and lightly so they enhance clarity without hurting frame rates.
* **`font_awesome_flutter`:** Crisp supplementary iconography alongside standard material icons where needed.
* **`marquee`:** Smooth scrolling text for long titles, notices, or banners that would otherwise overflow or truncate awkwardly.
* **`url_launcher`:** Opening external links, phone numbers, messaging/support channels, or external resources safely from the app.
* **`intl`:** Formatting dates, times, numbers, and currencies consistently for Arabic/locale needs.
* **`device_preview`:** Previewing and testing layouts across different screen sizes, densities, and orientations during development (disabled or guarded appropriately in production builds).

---

## 8. دليل الأداء الكامل (`Performance Guide`)

Performance is a core engineering requirement—not an afterthought after screens are built. Every screen, widget, and data flow should follow these rules:

### أ. الإكثار من `const` وتقليل إعادة البناء (`Minimize Rebuilds`)
* Mark widgets, constructors, `EdgeInsets`, `SizedBox`, `TextStyle` (when constant), `Icon`, and `Spacer` with `const` whenever their values are compile-time constants.
* Keep `BlocBuilder` / `BlocSelector` wrapped tightly around the exact widget subtree that depends on state—never wrap an entire heavy screen scaffold if only one list or card changes.
* Prefer `BlocSelector` when a widget only cares about a specific slice/field of a state object so unrelated state updates do not trigger rebuilds.

### ب. عزل `setState` واستخدام `ValueNotifier`
* **Never** call `setState` at a broad screen/page level for minor local UI toggles (such as toggling password visibility, expanding a small note, or switching a local chip).
* Either:
  1. Extract that small interactive piece into its own small `StatefulWidget` so only that leaf widget rebuilds, or
  2. Use a `ValueNotifier<T>` with `ValueListenableBuilder<T>` (and dispose of `ValueNotifier` and `TextEditingController` / `ScrollController` properly in `dispose()`).

### ج. القوائم والـ Scrolling (`Lists & Slivers`)
* Always use lazy builders (`ListView.builder`, `GridView.builder`, `SliverList.builder`) for dynamic or growing lists—never build large lists eagerly with `Column` + `.map(...).toList()`.
* Provide stable keys (`ValueKey` / item IDs) when list items can reorder, insert, or animate.
* Avoid putting `shrinkWrap: true` with `NeverScrollableScrollPhysics()` inside another scrollable unless the dataset is guaranteed tiny; prefer `CustomScrollView` with slivers (`SliverList`, `SliverGrid`, `SliverToBoxAdapter`) for mixed scrollable layouts.

### د. الصور والوسائط والـ Skeletons
* Use `cached_network_image` for network images and set sensible cache dimensions (`memCacheWidth` / `memCacheHeight`) when displaying thumbnails or avatars so huge full-resolution images aren't decoded into memory for small boxes.
* Use `shimmer` or `skeletonizer` to match layout structure during loading instead of jarring spinners or layout jumps.
* Keep `lottie` and `animate_do` animations lightweight, avoid running heavy looping animations off-screen or inside dense list items, and test scrolling smoothness on mid-range/low-end devices.

### هـ. الكاش، البيانات، والشبكة (`Caching & Connectivity`)
* Check network connectivity (`connectivity_plus`) cleanly through `core/utils/` and handle offline states gracefully with clear Arabic feedback rather than crashing or hanging silently.
* Use `Hive` for structured local caching/storage and `GetStorage` for fast lightweight key-value flags/settings, keeping read/write operations clean and avoiding redundant reads on every frame or widget build.
* Map and sanitize data cleanly in `models` and `datasources`, and translate `FirebaseAuthException`, `FirebaseException`, and other errors in `core/error/` into clear Arabic messages.

### و. الحفاظ على الحالة والذاكرة (`State Retention & Memory Safety`)
* Preserve screen/tab state intentionally where appropriate (such as `AutomaticKeepAliveClientMixin` or indexed/tabbed navigation when switching tabs shouldn't reset scroll or form state unnecessarily).
* Dispose all controllers (`TextEditingController`, `ScrollController`, `AnimationController`, `ValueNotifier`, stream subscriptions) when no longer needed to prevent memory leaks.

---

## 9. قواعد حجم الملفات وتنظيم الـ UI

* **Keep files small and focused:** Avoid dumping entire screens, complex cards, dialogs, forms, and helper methods into a single massive file.
* **Break UI into cohesive pieces:** Split a screen into clean sub-widgets inside `features/<feature_name>/presentation/widgets/` when a section has distinct visual structure or logic, or move truly cross-feature components into `core/widgets/`.
* **Keep `build()` clean and readable:** Extract complex conditional UI blocks or repeated card builders into small, dedicated widget classes or concise helper widgets rather than deeply nested widget trees.
* **Keep `onGenerateRoute` clean:** Keep route names in `core/routing/app_routes.dart` and route resolution logic in `core/routing/app_router.dart`, passing only the dependencies/arguments each target screen needs.

---

## 10. قائمة المراجعة قبل اعتماد أي Feature

Before moving from one feature to the next, verify every item below:

1. **Architecture & Folder Placement:**
   * Are `models`, `datasources`, `repositories`, `cubit`, `pages`, and `widgets` placed in their exact folders under `features/<feature_name>/` (no `domain` layer)?
   * Are shared constants in `core/constants/`, routes in `core/routing/`, error/Firebase handling in `core/error/`, helpers/connectivity in `core/utils/`, and reusable components in `core/widgets/`?
2. **DI & State Management:**
   * Are dependencies registered cleanly in `get_it`?
   * Is state managed via `Cubit` without broad `setState` calls, and are local UI updates isolated via small leaf widgets or `ValueNotifier`?
3. **Arabic & RTL:**
   * Is all visible text, validation, and error feedback in natural, clear Arabic with proper `RTL` layout and alignment?
4. **Performance & File Size:**
   * Are `const` constructors/widgets used generously, lists built lazily, controllers/notifiers disposed properly, and files kept compact and modular?