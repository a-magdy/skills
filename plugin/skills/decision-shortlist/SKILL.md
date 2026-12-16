---
name: decision-shortlist
description: Research a shortlist of products or options and build an interactive comparison page where filter sliders grow the options that match and shrink the rest, with real photos, independent review scores, collapsible pros and cons, a metrics table and a verdict. Use when the user is choosing between things to buy, rent or pick, even just two price offers, e.g. "help me choose between these", "compare these backpacks", "which of these should I get", "which of these two offers is better", "make a comparison page with filters", "shortlist these options", "review these and build a comparison". Not for comparing website design variants (use multi-variant-site-design), and not for recording a decision already made (use decision-log).
---

# Decision shortlist

This skill turns "help me choose between these" into a researched, interactive comparison page for any purchase: gadgets, bags, appliances, gifts, services, rentals. The user's shortlist goes in. Out comes one standalone HTML page with real photos, filter sliders that resize options by relevance and stick between visits, light and dark themes, collapsible pros and cons, a metrics table, a verdict and a list of honourable mentions.

Act as an advisor, not an order-taker. Suggest what the user hasn't thought of, and push back when a request would make the page less useful (see section 3).

**Starting point:** `assets/shortlist-template.html`. It is data-driven: copy it, fill in the one `DATA` block, and the page renders tiles, filters, cards, both tables, picks, honourable mentions and the footer from it. Don't hand-edit the engine below `DATA`. Its slider kinds, sticky filters and theme switch are already tested.

## 1. Pin down the brief (one short round)

Before researching, make sure you know:

- Who the choice is for and how they'll use it: the person, context, frequency and constraints (space, power, mobility, skill, health or dexterity).
- Must-haves and deal-breakers. These become the filter sliders.
- Taste words ("chic", "technical", "no budget brands"). These become a style or quality axis.
- The market: country, local currency, local shops, whether marketplaces abroad are acceptable, and import costs (VAT, customs) for brands sold only abroad.

- For anything priced by date (rentals, hotels, flights, tickets): the exact dates and times. Get this before collecting prices, because a different date means redoing every price. If the user can't be asked, use test dates and label every price with them.

- Who or how many, when it changes the price or the fit: number of people and their ages, quantity, contract length, size. If several set-ups are possible, treat each as a scenario (see "Scenarios, two prices and finalists").

**Read screenshots as part of the brief.** They often hold the dates, quantity, currency and discount. If your lookup gives exactly the same price for one set-up, that is probably the one the user searched for, so use it instead of an invented default.

**Interpret odd names.** Dictated messages garble brand names. Pick the likeliest match in the category, say in one line which one you assumed, and carry on.

**Two options are enough for a page.** When the user brings only two offers, widen the field to 6–8 with real alternatives and keep their two in the head-to-head. Give the quick verdict in the conversation first, then build.

If the user has already given this, don't ask again. Ask at most one round of questions. If details are missing, start anyway, turn the unknowns into sliders, and say which unknowns would change the pick.

## 2. Research each candidate

### Where to look

- **One respected independent score**, from the same source for every option where you can: the category's best hands-on tester (for example RTINGS, Wirecutter, OutdoorGearLab, Pack Hacker for bags), plus consumer organisations (Which?, Consumer Reports, Stiftung Warentest, Tænk, Testfakta and similar). Say so when a score is paywalled rather than guessing it.
- **Local prices** from the market's price-comparison site (PriceRunner, idealo, Prisjakt, Tweakers, Google Shopping). Open the offer list, not just the headline price, to see shop, shipping, delivery time and stock. For Shopify stores, `/products/<handle>.js` returns live variant availability and price.
- **Buyer ratings with review counts** from the biggest local retailer or marketplace. Treat them as a separate, weaker tier of evidence than expert tests. Score the exact branch or seller, not the brand, and show the review count next to the rating.
- **More than one source for the field.** Before narrowing, run 4–6 quick searches for the category's best-of guides beyond the main score source, forums included. Add any model that two or more of them recommend.
- **Unscored and new models stay in.** A model without a score, or launched in the last few months, still goes on the page if it fits the brief. Mark it "Not scored yet" or "New", and say who has reviewed it. A review by someone affiliated with the brand counts as marketing.
- **Live prices on booking sites.** With a browser tool, go through the booking steps as far as the extras and insurance pages, where the real add-on prices are. Stop before any personal details or payment. Put dates and filters in the URL where the site allows it, read the page text rather than screenshots, and keep each batch of browser steps short so a timeout doesn't lose the results. For many pages, start the work in the background and collect the results in a second step, or fetch and parse the listing pages from a tab that is already on the site.
- **Member prices.** Let the user sign in themselves, in a browser you can read. Then only read prices: never book, buy or change anything in the account.

### Hotels, travel and other bookings

- **Read the listing itself, not only reviews:** the fine print, house rules, the room or rate table, and the questions the property has answered. They hold the facts that change decisions.
- **Check the season.** Does the feature the user wants work on their dates (heated pools, opening hours, daylight, renovation work)? Prefer reviews from the same months.
- **Check that access is real and current.** "Has X" can mean X is at a sister property, a shuttle ride away, or free only until a date that has passed.
- **Check who may use it:** age, height, weight and occupancy limits, and the age at which a child is priced as an adult.
- **Record the practical terms:** check-in and check-out times, early or late options, cancellation deadline, payment method, documents needed, and what "all-inclusive" leaves out.
- **Separate the listing from the place.** A well-reviewed property can have a second listing with one review and a steep discount. Flag it, and suggest confirming with the property before paying.

### Collect for every option

- **Core specs.** The 3–6 numbers that matter for this category: size or capacity, weight, dimensions, power, battery, settings.
- **Category features, counted.** Count them; don't describe them loosely.
- **Scores and complaints.** The expert score, buyer rating and count, recurring complaints, and the warranty.
- **Best current local price**, including codes or sales, the shop and **stock**. Cached or fetched pages can be stale and may show an item as sold out when it isn't, so verify stock before stating it.
- **Colours or variants**, with the distinctive ones flagged.
- **Evidence level:** tested by an expert, one review, or buyer ratings only. Label estimated specs as estimates on the page.

### Compare the real total, not the sticker price

The cheapest headline price often isn't the cheapest choice. Before ranking:

- **Define one use case and price every option for it:** base price, usage charges (extra distance, refills, pages, energy), the add-ons the user wants, and unavoidable fees. Use that total as the tile price and on the budget slider, and break it down in `where`.
- **Use the same basis for every option.** If one seller's insurance includes tyres and glass, add those to the other seller's price too. One missing add-on can flip the verdict.
- **Show how the total moves:** a table row each for low, expected and high use, and the break-even point when two options are close.
- **Read what an add-on really covers.** "Zero excess" can mean damage but not theft, and a refund policy means paying first. List what stays uncovered under "Good to know".
- **When the seller gives only a price range,** set `price` to the low end and `priceMax` to the high end, and add a warning badge.
- **Calculate in one script** that holds the base prices, rates and add-ons and prints every total. When a price or date changes, rerun it and update all the text that repeats a total.

### Traps to check every time

- **Regional variants.** The cheapest listing may be another region's model, with the wrong voltage or plug, a different model number or no local warranty. Match the model code to the local version.
- **Single-listing deals.** A price from one shop can be the best value. Label it as one listing that may end, and name a widely stocked fallback.
- **Marketing posing as evidence.** "Test winner", "dentist recommended" or "#1 rated" in a listing title is the seller's claim unless you can find the test. Discount affiliate round-ups and sponsored articles, and say so when they make up most of a brand's buzz.
- **Variant mix-ups.** Double-check which version has which feature. Two sizes of the same model often differ.
- **Renamed or replaced models.** Match old reviews to the current model by dimensions and weight. Carry the old score over only when the specs match, and say so. List the superseded model under honourable mentions as "Replaced".
- **Date-dependent prices.** The same offer can cost several times more a few weeks later, and add-on prices move too. When the dates change, re-check every price and add-on.
- **Same product, different seller.** Check the maker or supplier directly as well as the comparison site, for the same dates and branch. The terms can differ more than the price.
- **The user's own quotes.** Two screenshots may be for different dates, branches or extras. Try to reproduce both before comparing them, and say so if you can't.
- **Member, app and public prices.** They can differ for the same thing. Record the public price before the user signs in, because it may be hard to get afterwards. Never compare one option's member price with another's public price.
- **Old answers.** Seller replies about fees, heating or opening times can be years old. Show the year and tell the user to confirm.
- **Claims wider than the check.** Write "all" or "every" only for what you opened. Otherwise write "not checked" or "most likely".

Keep a running list of the options you looked at and cut: name, price and a one-line reason (pricier sibling, no expert review, weaker score, fewer features, a cheaper alternative with more evidence). It becomes the honourable mentions. Don't leave a strong candidate there as "not checked": research it or say why it was cut. An unchecked one can turn out to beat the finalists.

Do most research inline, because each finding shapes the next search. If the list is long (8+ options) or the user asks for it, and the CLI has a subagent tool, give each agent one option or brand with the identical checklist, then cross-check any figures that disagree.

## 3. Push back and suggest

Do this at the start, while building and after every change. Keep each point to one line with a concrete alternative, then do what the user decides. Pushback informs the choice; it never blocks it.

**Sliders and filters**

- Before building, propose the slider set from the brief: the 5–8 criteria that separate the options, ranked by importance.
- Push back on a requested slider when its data is patchy (fewer than about 75 % of options have a value), when it duplicates another slider ("time per tank" next to "tank size"), when every option would pass it, or when it rests on your own judgement more than on data. Offer the better version: replace the duplicate, fold it into a multi-step needs slider, or fill the gaps with research first.
- Prefer one multi-step **needs** slider (none, some, demanding) over several checkboxes when the requirements build on each other.
- After each change, suggest 1–3 more sliders or toggles, best first, each with how solid its data is. Common ones: buy from a local shop, yearly running cost, noise, warranty length, weight, footprint, battery life, colours.

**Brands and models**

- When the user names a brand, look at its whole range, pick the models that fit the brief, and say plainly where the brand stands: evidence level, local availability, and how it compares with the leaders.
- Suggest brands and models the user didn't mention when independent tests rank them well, or when they beat a shortlisted option on value.
- Say when a brand doesn't fit the brief (promo or merch brands, travel-only versions, missing colours, no local seller), and suggest a replacement.

**Search targets**

- Name the better source when the obvious one is weak, for example "these are affiliate round-ups; the consumer organisations test this category".
- When two options are close, search for the specific fact that separates them rather than more general praise.

**Before the user buys or books**, compare the honourable mentions with the filters and scenario they are using now. Promote one to a full option if it beats the finalists, and say what changed your pick.

**If no option matches the user's filters**, say which two requirements conflict and which one costs least to relax.

**Before calling it done**, answer "is this the best selection?" yourself: what is solid, what is weak (price volatility, thin evidence, estimated specs), and which facts about the person would change the pick.

## 4. Get real photos

Aim for 2–4 photos per option: the main colour, a variant or key detail, and a scale or lifestyle shot if available. If the user is in a hurry, 1 or 2 are enough, and photos never hold up the recommendation. Never use photos of public figures. Keep photos next to the page in `img/` and reference them relatively, because hosted page viewers often block external images.

- **Fetch with the script.** Write a `products.json` keyed by the page's option ids, and run `scripts/fetch_product_images.py products.json` where shop sites are reachable, usually the user's own machine. Sandboxed agents often get 403 from shops and image CDNs.
  - **Config format:** `{"out": "<topic>-photos", "max": 4, "size": 720, "products": {"<id>": {"pages": [...], "direct": [...], "keywords": [...]}}}`.
  - **What it collects:** from each page it takes Shopify product images, JSON-LD product images, `og:image` and `<img>` tags that mention a keyword. It asks image CDNs for larger versions, skips share banners, slivers and duplicates, and writes a manifest, a `contact.html` and a zip.
  - **Pages and direct URLs:** price-comparison product pages work well. For marketplaces that block page fetches, collect gallery image URLs in a browser and list them under `direct`.
- **Fallback with a browser.** If a browser tool is available, open the product page, fetch each image as a blob in page JavaScript, and trigger an `<a download>`. **Wait 2.5–4 s between downloads**, or some get silently dropped. Then run `scripts/prep_images.py <src> <dst> [sheet.jpg]` to fit them to 720 px at JPEG quality 78 and build a contact sheet.
- **If a fetch is blocked across sites,** open one image in the tab first, so the page is on the image's own host, then fetch the rest from there.
- **Check every photo** on the contact sheet. Keep only the right model and colour. Drop share banners, duplicates, marketing infographics and photos of people. Name keepers `img/<id>-<variant>.jpg` and caption each one with its variant and price in `DATA.options[].photos`.
- **No photos yet?** The template draws a simple shape per option (`art.shape`: `top`, `wand` or `box`). Ship with those, say so, and add the photos later.

## 5. Build the page

The default output location is inside the calling repo: `comparisons/<topic>/index.html` plus `comparisons/<topic>/img/`. Copy the template there and fill in `DATA`:

- `topic` sets the storage keys. `title`, `kicker` ("<category> · N finalists · prices checked <date>"), `brief`, `basis` (price basis and score source), `person` ("Why it suits <person>") and `note` (how the filters behave).
- `sliders`, in this order: selective ones first, "up to" ones last. Kinds:
  - `cat`: a 3-stop categorical slider with "Any" in the middle.
  - `level`: a needs ladder. Each level names a grade key; an option grades 0 (miss), 1 (partial, grey chip) or 2 (full).
  - `min`: "at least", with an optional `soft` tolerance that turns a near miss into a grey chip.
  - `score`: ignored until moved. Start it at the lowest score on the page. When an option's score is `null`, a "Keep options with no score yet" checkbox appears, ticked by default. While it is ticked, those options get a grey chip; unticking it drops them.
  - `max`: "up to", for budget or weight.
  - Every `min` slider starts at or below the lowest value on the page, so its default really means "Any".
- Optional fields: `currency` (below), `photoRatio` (`"3/2"` for wide products such as cars; square by default), and `priceMax` on an option whose final price is a range.
- `options`. One entry per option, in display order, with content fields plus `v`, which holds the values the sliders read. Text supports `**bold**` and `[label](https://…)`, and everything else is escaped.
- `h2h` (optional), for two close rivals or the two offers the user brought. When the user has narrowed to three or four finalists, compare all of them in one table instead; the template's `h2h` takes two, so extend it. `picks`: best for the brief, best value, budget, and skip or splurge as fits.
- `table`. Grouped rows, with one cell per option in option order. A cell is a string or `[text, "best" | "bad" | "no"]`. Write "Not listed" or "Not checked", never a guess.
- `mentions` (the honourable mentions) and `footer` (sources, the date prices were checked, and volatility notes).

Outside `DATA`, replace the `<title>` and the page description in the head.

### Scenarios, two prices and finalists

The template doesn't have these yet. When they apply, extend the engine in the page's copy, not in the template, and test it like the rest.

- **Scenario switch.** When price or fit depends on who is going, quantity or configuration, give each option one entry per scenario: price, public price, units needed (rooms, packs) and what that buys. Switching updates tiles, cards, tables, honourable mentions and buy links. Write separate picks for each scenario, because the best option often changes.
- **One control panel.** Put the scenario switch in the filter panel, and the currency switch with it, with the tiles just above and the picks just below. The user should see the effect without moving between two places.
- **Two prices.** When the user has a member discount, show the signed-in price in bold with the public price and the saving beside it. Say which one the budget slider uses and when each was checked.
- **Finalists only.** When the user narrows to a few options, add a checkbox that hides the rest everywhere (tiles, cards, table columns, match count), and write picks for that smaller set.
- **One option for every scenario.** If the user wants a single answer, name the option with no deal-breaker in any scenario, even if another is better in one of them, and say where it is weakest.
- **"Check before you pay" list.** Add 5–10 short checks the user may not have thought of, some worded as questions to send to the seller.
- **State.** Keep the scenario in the filter hash. Reset clears the filters but leaves the scenario and currency alone.

### Currency switch

Add it when the purchase crosses borders: travel, imports, or sellers that charge in another currency. Set `currency: { base: "DKK", rates: { DKK: 1, USD: 0.14 } }`, with rates as units per 1 of the base.

- Get the rates from a source on the day. State the date, the source and that they are fixed in the footer, and that the user's bank rate will differ.
- Write amounts as `1,275 kr`, `800 USD` or `0.25 to 0.95 EUR`, with a comma for thousands. The engine converts them everywhere, slider labels included. Write the rates note the other way round (`USD 0.14`) so it isn't converted.
- Keep amounts that a contract sets in another currency (excess, deposit) in that currency in `DATA`, so they show exactly when it is selected.

### What the engine already does

- **Resize, don't dim.** Matches grow with an outline. A soft miss keeps its size with a grey chip. A hard miss shrinks, and its card collapses to a row with "Show details". Chips name the reason. Table columns follow the same states.
- **Lineup tiles** have a minimum width of about 112 px and a maximum of 240 px. Eight fit on one desktop row, and a wrapped last row can't stretch into giant tiles. With 9 or more options, widen the minimum to about 150 px so they form two balanced rows instead of leaving one tile alone.
- **Sticky filters.** State lives in a plain hash, `#f-<v1>-<v2>-…`, in slider order, written with `history.replaceState`. Many hosted viewers pass only a plain `#name`, never `?key=value`. It is also kept in `localStorage`. On load the hash wins, then the stored state, then the defaults. Values are clamped and re-written, and the hash clears when everything is at its defaults. Adding or reordering sliders changes the format, so old links fall back to the defaults.
- **Currency.** Sliders and links keep the base currency inside, so a link works in any currency. The viewer's choice is remembered.
- **Light and dark.** Colours are `light-dark()` tokens, so the page follows the viewer or system theme. An Auto / Light / Dark switch overrides it and is remembered. Photos sit on white tiles in both themes.
- **Reset** (disabled while everything is at its defaults) and **Esc** both reset the filters.

### Quality bar

- Extract the script and run `node --check`. Then render the page headless, if a browser is available, at desktop and phone widths in light and dark. Check that there are no script errors and no horizontal scroll, that the filters behave, that a filter hash round-trips, that the photos aren't distorted, and that no amount is left unconverted when there is a currency switch.
- Check that every table row has one cell per option, that no "undefined" or "NaN" shows, and that each scenario updates every price. Then look at a screenshot: passing checks don't show a lonely tile or a missing comma.

## 6. Deliver and iterate

- **Answer before the page is finished.** As soon as the research supports a pick, send it in the conversation with the runner-up, what to do now, and any deadline (free cancellation, last units, sale end). If the user says they need to decide quickly, stop polishing.
- **Use free cancellation.** When the best option has an open question, suggest holding a refundable one while the user asks the seller, and say when the hold must be cancelled.
- Open the page in a browser to check it. If the environment can publish hosted pages, publish it there with the `img/` files alongside, and report in one line what the page is.
- **Before republishing a hosted page, check who can see it.** If it's public, a republish changes what everyone with the link sees, so confirm with the user first. Before adding personal details (children's ages, travel dates, member prices) to a public page, say what will become visible. If the user's reply doesn't settle it, publish the version without them.
- Product photos belong to their retailers or brands. Keep them out of anything published publicly unless you have the rights, and say so if the user makes a page with photos public.
- With the template, adding, removing or reordering options means editing `options`, the matching table cells, `picks`, `h2h` and the finalist count in `kicker`. Nothing else needs to change.
- When one message asks for a quick change and a slow one, deliver the quick one first. Before a re-check that takes several minutes, say what is being checked and why it takes a while.
- When new facts change an earlier verdict, say so plainly at the top of the reply, with the old and new figures.
- End with what the user must arrange before buying or using it (documents, deposit, deadlines), when there is something.
- After each change, say in a line or two what changed and suggest the next sliders, brands or checks. Keep replies short; the page holds the detail.

## Lessons learned

- Double-check which variant has which feature before writing it.
- When the user says a stock or price fact is wrong, re-verify it at the source and fix the page. Don't defend a cached fetch.
- The cheapest listing is often the wrong regional model. Check the model code against the local version.
- Price-comparison sites can use a dark social-share banner as `og:image`. The fetch script skips the common one, but check the contact sheet anyway.
