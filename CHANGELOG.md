# Changelog

## 0.5.5-forever.3

Based on Raka's 0.5.5.

- Loads on WoW Forever (1.60.1). The original only lists Retail and uses chat functions that Forever only has as deprecated fallbacks.
- Hides the chat text behind the embedded Skada window. Blizzard prints notices like "You have been disconnected from Blizzard services" into every chat window, so they showed up behind the meter. The lines are kept, only not drawn.
- New: `/scfi offset <left> <right> <top> <bottom>` moves the edges of the Skada window, for chat backgrounds that aren't centered on the chat window.
- Works in the tenth chat window too.
