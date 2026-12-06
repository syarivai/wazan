---
title: Content sources
description: Every open source that feeds the vocabulary deck, what it provides, and its licence. Check before adding a field to a card or a source to the pipeline.
category: reference
---

# Content sources

Constraint from the BRD: content and content tooling are free or open-source; the published deck carries its own
open licence (CC BY-SA 4.0) and every card field records which source it came from.

| Source                                                                      | Provides                                                            | Licence                      | Use                                                              |
| --------------------------------------------------------------------------- | ------------------------------------------------------------------- | ---------------------------- | ---------------------------------------------------------------- |
| [wordfreq](https://pypi.org/project/wordfreq)                               | Combined Arabic frequency ranking (Wikipedia, subtitles, news, web) | MIT code · CC BY-SA 4.0 data | Primary ranking signal (word forms — lemmatise first)            |
| [Leipzig Corpora Collection](https://wortschatz.uni-leipzig.de/en/download) | Word-form frequency lists, 10k–1M                                   | CC BY 4.0                    | Cross-check ranking                                              |
| [Leeds Internet Corpus](http://corpus.leeds.ac.uk/list.html)                | Web-corpus frequency lists                                          | CC BY 2.5                    | Cross-check ranking                                              |
| [OpenSubtitles lists](https://github.com/hermitdave/FrequencyWords)         | 50k word forms from subtitles                                       | CC BY-SA 4.0                 | Spoken-register signal, secondary                                |
| [KELLY Arabic list](https://ssharoff.github.io/kelly)                       | ~9,000 lemmas, CEFR-levelled, English glosses                       | CC BY-NC-SA-ND 2.0           | **Private reference only** — no derivatives may be redistributed |
| [Wiktionary via kaikki.org](https://kaikki.org/dictionary/)                 | Vowelised form, root, pattern, English gloss, some examples/audio   | CC BY-SA 3.0 / GFDL          | Primary annotation source; coverage uneven, check per word       |
| [CAMeL Tools](https://aclanthology.org/2020.lrec-1.868) + CAMeL Morph MSA   | Lemma, root, pattern, diacritisation for any word form              | MIT toolkit (verify DB)      | Lemmatisation and annotation fallback; human spot-checks         |
| [Quranic Arabic Corpus](https://corpus.quran.com/)                          | Root and lemma for every Quran word                                 | GPL                          | Quranic-frequency tag                                            |
| Cloud TTS (Google / Azure / Amazon MSA voices)                              | Synthetic audio from vowelised text                                 | Vendor terms, free tier      | v1 audio, generated once and cached; verify current allowance    |
| [Lingua Libre](https://lingualibre.org/)                                    | Human pronunciation recordings where they exist                     | CC BY-SA 4.0                 | Preferred over TTS when a recording exists                       |

Excluded: _A Frequency Dictionary of Arabic_ (Buckwalter & Parkinson, Routledge) — copyrighted, no redistribution
licence.

Indonesian glosses are author-written (or machine-translated then reviewed) and carry the deck's licence.
