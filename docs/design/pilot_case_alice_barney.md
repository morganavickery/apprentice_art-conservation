# Pilot Case: Alice Barney in White Satin

**Object:** Hubert Vos, *Alice Barney in White Satin*, 1894. Oil on canvas, 183.2 × 107.0 cm (72 1/8 × 42 1/8 in.).
**Holder:** Smithsonian American Art Museum (SAAM), object number 1976.154. Gift of Laura Dreyfus Barney and Natalie Clifford Barney in memory of their mother, Alice Pike Barney.
**Source page:** https://americanart.si.edu/artwork/alice-barney-white-satin-25783
**Treatment source:** SAAM blog, "Spring Cleaning for Alice Pike Barney" (byline SAAM Staff, April 12, 2011; the URL path says 2011/12): https://americanart.si.edu/blog/eye-level/2011/12/835/spring-cleaning-alice-pike-barney

Status: the pilot case, opening case, and demo object (see `case_candidates.md`). Conditions are authored as `.tres` (`games/conservator/items/vos_alice_barney.tres`). Drafted from published sources; not yet reviewed by a conservator.


## Idea

Fold the real object's technical study, conservation history, and exhibition history into the game, so players learn about the actual artwork. In the campaign, the player's case mirrors the treatment the painting actually received.

Players can look up details about each piece. Some details will not be available, and that is fine: gaps in the record are the reality of the field.


## Framing

The player works in a modern, present-day conservation lab and functionally relives and re-enacts past conservations that happened. For this case, the painting arrives in its pre-treatment state, as it was when it came to SAAM's Lunder Conservation Center (treated c. 2011), and is treated in the modern lab.

Implications:

* **Intake** presents the painting as it arrived: surface dirt, yellowed varnish, small losses along the edge.
* **Examination** uses present-day tools. The source names only "careful testing," so which tools reveal what is authored, grounded in what is standard for these conditions (e.g., UV for natural resin varnish).
* **The object file** is thin, and that is the point: the published record is a short blog post and a collection entry. The player learns early that most objects arrive with partial records.
* **Debrief** compares the player's treatment with what Claire Walker did, step by step.
* **Treatment choices** must respect what is sourced: the real treatment was a clean, sequential chain, so skipping testing, working out of order, or using non-reversible materials exist as choices with consequences, not as the expected path.


## Available material

| Material | Where | License status |
|----|----|----|
| Main image (post-treatment) | Smithsonian Open Access | CC0 (logged in `ASSET_LOG.csv` as `art/vos_alice_barney.jpg`). The SAAM page shows "Free to use"; confirm the CC0 statement in the Open Access API record |
| Before-and-after image of varnish removal | SAAM blog | Not confirmed as CC0. Design reference only (for tuning the varnish overlay); not traced or shipped |
| Photo of the conservator at work | SAAM blog | Same as above |
| Blog text (treatment description) | SAAM blog | **Not CC0.** Use as a factual source, write our own wording, cite it |
| Collection record (dimensions, credit line, subject terms) | SAAM website | Factual data; cite it |

No UV, raking light, X-radiograph, or detail images are published.


## Source facts relevant to conservation

Paraphrased from the SAAM blog and collection record. Not for in-game use as written.

**Object**

* Full-length portrait of Alice Pike Barney in a white satin dress; SAAM's subject terms list it as a wedding dress.
* Large: 183.2 × 107.0 cm. Not on view as of the last check.
* Artist: Hubert Vos, born Maastricht 1855, died New York City 1935.

**Condition (before treatment)**

* Surface dirt, which darkens the image and speeds the deterioration of the artist's materials.
* Natural resin varnish, yellowed and darkened with age, giving the painting a yellow cast. It masked the colors, especially the play of warm and cool pastel tones in the dress.
* Several small losses along the edge.
* No cracks, prior restorations, or structural problems are mentioned.

**Treatment (c. 2011, Lunder Conservation Center)**

* Treated by Claire Walker, Samuel H. Kress Fellow in Paintings Conservation. No supervisor is named.
* Brought to the lab because of the dirt and discolored varnish; framed as routine maintenance, with no exhibition or loan mentioned.
* Steps, in order:

  
  1. Testing ("careful testing"; method not named).
  2. Surface dirt removed with a pH-balanced, water-based solution.
  3. Discolored varnish removed with a solvent gel (solvent not named).
  4. New synthetic, non-yellowing varnish applied for even saturation and sheen.
  5. Small edge losses inpainted with a varnish-based conservation paint that the next conservator can easily remove.

**Other threads with game potential**

* The sitter, Alice Pike Barney, was an artist herself (SAAM's terms list painter, designer, pastelist), and several of her works are in SAAM's collection. Her daughters gave the painting.
* The conservator was an early-career fellow, which mirrors the apprentice.


## Candidate conditions

Each maps to something in the real record. Severity and appearance are authored; the existence of the condition is sourced.

| Condition | Revealed by | Real-world basis | Treatment decision |
|----|----|----|----|
| Surface grime | Visible light | Surface dirt removed with a water-based solution | Spot test, then surface clean. Must come before varnish removal. |
| Discolored varnish | Visible light, UV (authored) | Yellowed natural resin varnish removed with a solvent gel | Spot test, remove varnish, then revarnish with a non-yellowing synthetic varnish. |
| Paint loss (edges) | Visible light, raking light | Small edge losses inpainted | Inpaint with a removable paint, after revarnishing. A lesson in reversibility: the next conservator must be able to undo it. |

Not sourced, so authored or unused unless a conservator confirms: UV fluorescence appearance, whether the losses needed filling before inpainting, the solvent and varnish products, crack patterns.


## Design implications

* **Reference, not prerequisite.** Real-world information lives in an in-game object file the player can consult, and in a debrief that compares the player's choices with the real treatment.
* **Gaps are content.** Each record section can be documented, partial, unknown, or disputed. "Testing method not recorded" is a real answer.
* **Base asset is the post-treatment photo.** Condition layers recreate the painting's pre-treatment state.
* **The chain teaches order.** Each step depends on the one before (clean, remove varnish, revarnish, inpaint), so the mentor rules can react to sequencing.
* **Examination modes are authored.** With no published technical images, UV and raking light views are built from the shared overlay library.
* **Data model:** items need sourced reference records (overview, condition and treatment history, provenance, citations), defined with the item data model in `games/conservator/`, since they are specific to art objects.
* **Looking something up is an action.** It should go through `EventBus`, so mentor rules can react and Telemetry can log it.


## Open questions

- [x] Framing: modern lab re-enacting the painting's arrival at the Lunder Conservation Center (see Framing)
- [ ] Which steps the player performs at rank 1, and which the mentor models (also in `case_candidates.md`)
- [ ] What does the varnish look like under UV? (Ask a conservator.)
- [ ] Were the edge losses filled before inpainting, or inpainted only?
- [ ] Confirm the CC0 statement for the main image in the Open Access API record
- [ ] Can the Lunder Conservation Center share the fuller treatment report, or act as an SME?
- [ ] How the game credits SAAM without implying endorsement
- [ ] How much of Alice Pike Barney's own story to include in the object file


