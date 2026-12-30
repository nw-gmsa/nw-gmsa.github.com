<div class="alert alert-danger" role="alert">
This page is a draft, shared for comment. It is not yet linked from the menu, and is subject to change.
</div>

<div class="alert alert-info" role="alert">
This page is published from Chapter 15: EU Reports and the NHS England Single Patient Record of the Health Interoperability Handbook.
Edit the handbook, not this page.
</div>

> **Early view.** The NHS Single Patient Record (SPR) has not yet published its
> report formats. This chapter sets out the current working belief: that the SPR
> will follow the HL7 Europe report standards, as described below. It will be
> updated as the position firms up.

### One pattern, three reports

*Shared Care Records and the SPR* (Health Interoperability Handbook) described reports leaving the
running line and being delivered to the depots: regional shared care records
and the SPR. It asked how each report should arrive: as a PDF, as a readable
HTML document, or as a readable document with structured data.

The answer now looks likely to come from Europe. HL7 Europe has written report
standards for the European Health Data Space (EHDS), and the SPR's approach is
believed to be similar. Three report sources are in view:

| Source | What it sends | Standard it is expected to follow |
|---|---|---|
| **NIR**, the National Imaging Registry | Imaging reports | [HL7 Europe Imaging Report](https://hl7.eu/fhir/imaging/1.0.0-ballot/en/index.html) (1.0.0 ballot) |
| **NHS Pathology** | Pathology reports and results | [HL7 Europe Laboratory Report](https://build.fhir.org/ig/hl7-eu/laboratory/) (continuous build) |
| **UGR**, the Unified Genomic Record | Genomic test reports | [HL7 Europe Laboratory Report](https://build.fhir.org/ig/hl7-eu/laboratory/), with genomic content added |
{:.grid}

NIR already has most of its infrastructure in place (see
[Diagnostic API Patterns: National Imaging Registry](APIPatterns.html#radiology-national-imaging-registry)).
However, an Imaging Report has **not yet been specified for NIR**: current work
is looking at sharing the images themselves through the National Record
Locator (NRL). The HL7 Europe Imaging Report is shown here as the likely
direction for the report, not an agreed one. Pathology and genomics share one
standard.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eu-reports-spr.svg" alt="EU reports for the Single Patient Record: imaging, pathology and genomics"/>
<br clear="all"/>
<p class="figureTitle">EU reports for the Single Patient Record: imaging, pathology and genomics</p>

Each report is sent as a **FHIR Document**. These match the two sidings at the
SPR depot: the document is found through the **National Record Locator
(NRL)**, and its data is held by the **Patient Data Manager (PDM)**.

The chapter is in two parts, following the order in which a report can be
built:

- **[Part 1: the report as narrative](#part-1-the-report-as-narrative).** The
  `Composition`: the readable report, divided into standard sections. This is
  what a clinician reads, and it works on its own.
- **[Part 2: adding structured data](#part-2-adding-structured-data).** Coded
  entries attached to each section, defined by archetypes, so systems can use
  the data without reading the text.

### Part 1: The report as narrative

#### What a composition is

[Informatics and Implementation Models](InformaticsModels.html#compositions-the-record-as-documents)
introduced the **composition**: the record as a document, with a header (who,
when, where) and sections under agreed clinical headings. Each section has a
code, a title and its **narrative**: the readable text for that heading. In a
FHIR Document the narrative is held in `section.text`, and the EU standards make
it mandatory: every section must have some.

The diagrams below show the narrative sections of each report, using the same
colours as [Informatics and Implementation Models](InformaticsModels.html#compositions-the-record-as-documents). On the left is who or what writes each section. Sections
with a solid border are required by the EU standard, dashed ones are optional,
and **amber** ones are not yet covered by the EU standard, so the NHS would need
to add them. Each section name is followed by its LOINC code in brackets, or
*NW code* where the NW Genomics guide uses its own.

#### Imaging (NIR)

> **Not yet specified for NIR.** No Imaging Report has been specified for NIR.
> Current work is looking at sharing images through the NRL. The diagram shows
> what the HL7 Europe Imaging Report would contain if NIR adopts it.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eu-imaging-report-composition.svg" alt="EU Imaging Report: the narrative sections"/>
<br clear="all"/>
<p class="figureTitle">EU Imaging Report: the narrative sections</p>

The imaging report has the most settled structure. Four sections are always
present: the **imaging study**, the **order**, the **clinical history** and
the **procedure**. The radiologist's **findings**, **impressions**,
**recommendations** and **communications** follow. Content comes from four
places: the RIS, PACS, the EPR and the radiologist's reporting system. A
department not yet ready to split the report can send all the text in a single
section (LOINC LP173421-1) and add sections later.

#### Pathology reports (NHS Pathology)

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eu-pathology-report-composition.svg" alt="Cancer pathology report: the narrative sections"/>
<br clear="all"/>
<p class="figureTitle">Cancer pathology report: the narrative sections</p>

The example is a **pathology report**, such as a cancer resection report. It
follows the
[Cancer Pathology Report](https://kevinmayfield.github.io/CancerPathologyReport/en/StructureDefinition-CancerPathologyComposition.html)
proof of concept, which builds on the EU Laboratory Report.

- **Referral and specimen:** why the specimen was sent and the test
  requested, and the specimen itself: type, collection and receipt. These open
  the report in the same way as the genomic report below, so pathology and
  genomic reports start alike. They are not in the proof of concept yet, and
  the Specimen section's code is still to be agreed.
- **Surgical pathology:** the pathologist's narrative report, under the
  headings clinicians already know: clinical history, site of origin, gross
  description, microscopic observation and final diagnosis. The headings use
  the internationally agreed LOINC codes (NAACCR Volume V), also used in the US.
- **Synoptic report:** the dataset items (histology, grade, tumour size, TNM
  stage and tumour markers) as a readable table, following the RCPath datasets.
- **Comments:** the laboratory's comments and advice.

The EU standard explicitly leaves out **histopathology**, so all but the
comments are NHS additions for now. The clinical history heading overlaps with
the referral; whether it stays under surgical pathology is still to be agreed. The proof of concept is not endorsed by NHS England or
HL7; it shows how the gap could be filled.

Pathology's **discrete results**, such as a full blood count, are different:
they are structured data first, with little narrative. They are covered in
[Part 2](#pathology-discrete-results-structured-from-the-start).

#### Genomics (UGR)

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eu-genomics-report-composition.svg" alt="Genomic report: the narrative sections"/>
<br clear="all"/>
<p class="figureTitle">Genomic report: the narrative sections</p>

The example follows the NW Genomics
[Composition Genomic Report](StructureDefinition-Composition-GenomicReport.html),
which sets out the report in the order recommended by the ACGS: the referral
and the specimen, the headline result shown first, the variant table, results
from other laboratories, the interpretation, recommendations, and the method
and its limitations.

The EU standard also leaves out **medical genetics**, so the genomic sections
are NHS additions. The NW guide codes most sections in LOINC, with its own codes
where LOINC has none. Its Specimen section uses a SNOMED CT code, which is to be
reviewed.

#### The narrative in HL7 v2

##### How the narrative travels today

In the NHS, reports reach EPRs and shared care records as HL7 v2 `ORU_R01`
messages. The narrative is usually in one of two forms:

- **A PDF document**, in an `OBX` of type `ED` (encapsulated data).
- **Plain text**, in `OBX` segments of type `TX` or `ST`, often one segment per
  line of the printed report.

Neither form tells the receiver where one section ends and the next begins. A
PDF is a sealed container, and as the attested report it can't safely be taken
apart.
Text lines have headings only as words in capitals, which a receiver would have
to guess at. Neither can fill a Composition's sections reliably.

**Example 1: a cancer pathology report as a PDF (today).** The examples in this
chapter are shortened, use fictitious patients, and are based on the cancer
pathology report above.

```
MSH|^~\&|LIMS|RBV|RIE|699X0|20261215103000+0000||ORU^R01^ORU_R01|PATH-261215-0001|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
ORC|RE|EPR-26-41022^RBV|H26-04117^RBV||CM
OBR|1|EPR-26-41022^RBV|H26-04117^RBV|HIST^Histopathology^L|||20261210091500+0000|||||||||||||||20261215102500+0000||SP|F
OBX|1|ED|1054291000000102^Cellular pathology report^SNM3|1|^application^pdf^Base64^JVBERi0x...||||||F|||20261215102500+0000
```

**Example 2: the same report as text lines (today).** The headings are just
text. Nothing marks *Clinical history* as LOINC `22636-5`.

```
MSH|^~\&|LIMS|RBV|RIE|699X0|20261215103000+0000||ORU^R01^ORU_R01|PATH-261215-0002|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
ORC|RE|EPR-26-41022^RBV|H26-04117^RBV||CM
OBR|1|EPR-26-41022^RBV|H26-04117^RBV|HIST^Histopathology^L|||20261210091500+0000|||||||||||||||20261215102500+0000||SP|F
OBX|1|TX|1054291000000102^Cellular pathology report^SNM3|1|CLINICAL HISTORY||||||F|||20261215102500+0000
OBX|2|TX|1054291000000102^Cellular pathology report^SNM3|1|Right hemicolectomy for caecal tumour.||||||F|||20261215102500+0000
OBX|3|TX|1054291000000102^Cellular pathology report^SNM3|1|||||||F|||20261215102500+0000
OBX|4|TX|1054291000000102^Cellular pathology report^SNM3|1|MACROSCOPY||||||F|||20261215102500+0000
OBX|5|TX|1054291000000102^Cellular pathology report^SNM3|1|Right hemicolectomy, 245 mm long. Ulcerated tumour||||||F|||20261215102500+0000
OBX|6|TX|1054291000000102^Cellular pathology report^SNM3|1|in the caecum, 42 mm in maximum dimension.||||||F|||20261215102500+0000
OBX|7|TX|1054291000000102^Cellular pathology report^SNM3|1|||||||F|||20261215102500+0000
OBX|8|TX|1054291000000102^Cellular pathology report^SNM3|1|MICROSCOPY||||||F|||20261215102500+0000
OBX|9|TX|1054291000000102^Cellular pathology report^SNM3|1|Moderately differentiated adenocarcinoma invading||||||F|||20261215102500+0000
OBX|10|TX|1054291000000102^Cellular pathology report^SNM3|1|through the muscularis propria into pericolic fat.||||||F|||20261215102500+0000
OBX|11|TX|1054291000000102^Cellular pathology report^SNM3|1|||||||F|||20261215102500+0000
OBX|12|TX|1054291000000102^Cellular pathology report^SNM3|1|CONCLUSION||||||F|||20261215102500+0000
OBX|13|TX|1054291000000102^Cellular pathology report^SNM3|1|Caecum, right hemicolectomy: adenocarcinoma, pT3 pN0 (0/18).||||||F|||20261215102500+0000
```

##### What would support a Composition: one OBX per section

To fill a Composition, the sender keeps sending text, but **codes each
section**: one or more `OBX` segments per section, each carrying the section's
code. This is a small step from Example 2. The text is the same; what changes
is that each piece now says which section it belongs to.

- **`OBX-3`** carries the section code (LOINC) and heading, which become
  `section.code` and `section.title`.
- **`OBX-4`**, the sub-ID, shows how sections nest: `1.1` to `1.5` sit under
  section `1`.
- **`OBX-5`** carries the section's narrative as text: `FT` (formatted text) or
  `ST` (a string). The integration engine wraps it in HTML to make
  `section.text`.

`FT` is preferred: a whole section fits in one `OBX`, and line breaks are kept
with the `\.br\` escape. `ST` is closer to how many systems send text today,
one line per `OBX`, but each value is short, so a section may take several
`OBX` segments with the same `OBX-3` and `OBX-4`, joined in order.

Senders that can produce HTML could instead use an `ED` with `TEXT^HTML`, as
the NW Genomics UGR feed does.
That keeps richer layout such as tables, but text is simpler for most LIMS and
reporting systems to send. The section codes matter more than the format.

**Example 3: the same report, one FT per section (proposed).** Example 2's
text, with each section coded. The PDF can still travel as the last `OBX` for
EPRs that rely on it.

```
MSH|^~\&|LIMS|RBV|RIE|699X0|20261215103000+0000||ORU^R01^ORU_R01|PATH-261215-0003|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
ORC|RE|EPR-26-41022^RBV|H26-04117^RBV||CM
OBR|1|EPR-26-41022^RBV|H26-04117^RBV|60567-5^Comprehensive pathology report panel^LN|||20261210091500+0000|||||||||||||||20261215102500+0000||SP|F
OBX|1|FT|11529-5^Surgical pathology study^LN|1|Surgical pathology||||||F|||20261215102500+0000
OBX|2|FT|22636-5^Clinical history^LN|1.1|Right hemicolectomy for caecal tumour.||||||F|||20261215102500+0000
OBX|3|FT|22633-2^Site of origin^LN|1.2|Caecum, with terminal ileum and appendix.||||||F|||20261215102500+0000
OBX|4|FT|22634-0^Gross description^LN|1.3|Right hemicolectomy, 245 mm long. Ulcerated tumour\.br\in the caecum, 42 mm in maximum dimension.||||||F|||20261215102500+0000
OBX|5|FT|22635-7^Microscopic observation^LN|1.4|Moderately differentiated adenocarcinoma invading\.br\through the muscularis propria into pericolic fat.||||||F|||20261215102500+0000
OBX|6|FT|22637-3^Final diagnosis^LN|1.5|Caecum, right hemicolectomy: adenocarcinoma, pT3 pN0 (0/18).||||||F|||20261215102500+0000
OBX|7|FT|60568-3^Pathology synoptic report^LN|2|Histology: Adenocarcinoma\.br\Maximum tumour size: 42 mm||||||F|||20261215102500+0000
OBX|8|FT|48767-8^Annotation comment^LN|3|Discussed at the colorectal MDT on 17 December.||||||F|||20261215102500+0000
OBX|9|ED|1054291000000102^Cellular pathology report^SNM3|4|^application^pdf^Base64^JVBERi0x...||||||F|||20261215102500+0000
```

**Example 4: the same report as ST lines, coded by section (proposed).** The
closest to Example 2: still one line per `OBX`, but every line carries its
section's code and sub-ID. The gross description and microscopic observation
each take two lines. The synoptic report and PDF are left out to keep it short.

```
MSH|^~\&|LIMS|RBV|RIE|699X0|20261215103000+0000||ORU^R01^ORU_R01|PATH-261215-0004|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
ORC|RE|EPR-26-41022^RBV|H26-04117^RBV||CM
OBR|1|EPR-26-41022^RBV|H26-04117^RBV|60567-5^Comprehensive pathology report panel^LN|||20261210091500+0000|||||||||||||||20261215102500+0000||SP|F
OBX|1|ST|11529-5^Surgical pathology study^LN|1|Surgical pathology||||||F|||20261215102500+0000
OBX|2|ST|22636-5^Clinical history^LN|1.1|Right hemicolectomy for caecal tumour.||||||F|||20261215102500+0000
OBX|3|ST|22633-2^Site of origin^LN|1.2|Caecum, with terminal ileum and appendix.||||||F|||20261215102500+0000
OBX|4|ST|22634-0^Gross description^LN|1.3|Right hemicolectomy, 245 mm long. Ulcerated tumour||||||F|||20261215102500+0000
OBX|5|ST|22634-0^Gross description^LN|1.3|in the caecum, 42 mm in maximum dimension.||||||F|||20261215102500+0000
OBX|6|ST|22635-7^Microscopic observation^LN|1.4|Moderately differentiated adenocarcinoma invading||||||F|||20261215102500+0000
OBX|7|ST|22635-7^Microscopic observation^LN|1.4|through the muscularis propria into pericolic fat.||||||F|||20261215102500+0000
OBX|8|ST|22637-3^Final diagnosis^LN|1.5|Caecum, right hemicolectomy: adenocarcinoma, pT3 pN0 (0/18).||||||F|||20261215102500+0000
OBX|9|ST|48767-8^Annotation comment^LN|3|Discussed at the colorectal MDT on 17 December.||||||F|||20261215102500+0000
```

**Example 5: an imaging report in sections.** The same approach works for
imaging, using the HL7 Europe Imaging Report's section codes.

```
MSH|^~\&|RIS|RBV|RIE|699X0|20261216143000+0000||ORU^R01^ORU_R01|RAD-261216-0001|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
OBR|1|EPR-26-41187^RBV|RAD26-7731^RBV|CTCAP^CT chest abdomen pelvis^L|||20261216110000+0000|||||||||||||||20261216142500+0000||CT|F
OBX|1|FT|55115-0^Order^LN|1|Staging, caecal adenocarcinoma.||||||F
OBX|2|FT|59776-5^Findings^LN|2|No liver lesions.\.br\No lung nodules.\.br\No enlarged nodes.||||||F
OBX|3|FT|19005-8^Impressions^LN|3|No evidence of metastatic disease.||||||F
```

##### From v2 to the Composition

| HL7 v2 `ORU_R01` | FHIR Document |
|---|---|
| `OBX-3` code (for example `22636-5^Clinical history^LN`) | `section.code` and `section.title` |
| `OBX-4` sub-ID (`1`, `1.1`, `1.2`) | Sections and the subsections nested inside them |
| `OBX-5` as `FT` | `section.text`: wrapped in HTML, with `\.br\` becoming a line break |
| Several `OBX-5` as `ST`, with the same `OBX-3` and `OBX-4` | `section.text`: the lines joined in order and wrapped in HTML |
| `OBX-5` as `ED` `TEXT^HTML` (alternative) | `section.text`, after checking it is valid FHIR narrative |
| `OBX` with the PDF (`ED` `application^pdf`) | The attested PDF, kept alongside the document |
| `OBR-4`, `OBR-25` | `Composition.type`, `Composition.status` |
{:.grid}

The sections should come from the system where the report is written, the
LIMS or the reporting system, not be extracted from the PDF afterwards.

### Part 2: Adding structured data

#### Archetypes on the sections

A section can also carry **entries**: the coded data behind its text, such as a
specimen, a variant or a TNM stage. Each kind of entry is defined once, as an
**archetype** ([Informatics and Implementation Models](InformaticsModels.html#archetypes)): a FHIR profile
or an openEHR archetype for one clinical concept. The structured data is also
gathered on a `DiagnosticReport` paired with the Composition, which is what the
SPR's Patient Data Manager holds.

So a report is built in layers:

1. **The base composition**, from the HL7 Europe standard: the header, the
   rules for sections, and the comments section.
2. **The sections**, from Part 1, each with an agreed code, heading and
   narrative.
3. **The archetypes**, attached to each section, saying what its entries are.

The same archetype can be reused across reports: the specimen in a genomic
report and in a cancer pathology report is the same concept. The diagrams below
show the sections on the left and the archetypes of their entries on the right.
FHIR profiles are named for every entry; openEHR archetypes (from the
[openEHR CKM](https://ckm.openehr.org/ckm/), shown without the `openEHR-EHR-`
prefix) only where there is a clear match. The rest are still to be mapped.

#### Imaging: the EU Imaging Report

<img style="float:none;display:block;max-width:100%;padding:3px;" src="imaging-report-archetypes.svg" alt="Imaging Report: each section and the archetypes of its entries"/>
<br clear="all"/>
<p class="figureTitle">Imaging Report: each section and the archetypes of its entries</p>

The HL7 Europe Imaging Report defines entries for its sections: the imaging
study, the order, the acquisition and radiation dose, the earlier studies
compared with, the imaging findings and key images, the conclusion,
recommendations and who was told. As with the narrative, this is not yet
specified for NIR.

**The history section is shown as text only.** The EU standard allows it to
carry the patient's problems, implants, medication and vital signs as
structured entries. But that is what the
[Patient Summary](#the-international-patient-summary) is for. Where a Patient
Summary is available, the imaging report doesn't need to repeat it: a short
text summary of the history relevant to the study is enough, and the detail
stays in one place. This is a proposed simplification for the NHS, not part of
the EU standard.

#### Cancer pathology: the Cancer Pathology Report

<img style="float:none;display:block;max-width:100%;padding:3px;" src="cancer-pathology-archetypes.svg" alt="Cancer Pathology Report: each section and the archetypes of its entries"/>
<br clear="all"/>
<p class="figureTitle">Cancer Pathology Report: each section and the archetypes of its entries</p>

In the [Cancer Pathology Report](https://kevinmayfield.github.io/CancerPathologyReport/en/StructureDefinition-CancerPathologyComposition.html)
proof of concept, the surgical pathology narrative has only two entries: the
specimen (site of origin) and the primary cancer (final diagnosis). The
referral and specimen sections carry the same archetypes as in the genomic
report: the test request, the clinical indication and the specimen. The coded
data sits in the **synoptic report**: histology, grade, tumour size, TNM stage
and tumour markers, the COSD Pathology items that already go to the National
Disease Registration Service. The narrative and the synoptic report describe
the same findings, one for people and one for systems.

#### Genomics: the NW Genomics Genomic Report

<img style="float:none;display:block;max-width:100%;padding:3px;" src="genomic-report-archetypes.svg" alt="Genomic Report: each section and the archetypes of its entries"/>
<br clear="all"/>
<p class="figureTitle">Genomic Report: each section and the archetypes of its entries</p>

Most of the genomic report's archetypes are genomic: variants, genotypes,
haplotypes and their diagnostic and therapeutic implications, from NW profiles
that follow the international
[HL7 Genomics Reporting](https://hl7.org/fhir/uv/genomics-reporting/) standard,
as proposed in UGR Delivery. Only the general concepts
(the request, the clinical indication, the specimen, other laboratory results)
have a clear openEHR match today.

#### Pathology discrete results: structured from the start

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eu-pathology-results-composition.svg" alt="EU Laboratory Report for NHS Pathology discrete results: the Composition and its sections"/>
<br clear="all"/>
<p class="figureTitle">EU Laboratory Report for NHS Pathology discrete results: the Composition and its sections</p>

Discrete results, such as a full blood count or urea and electrolytes, are what
the EU Laboratory Report was designed for. Here the structured data comes
first: the coded values, ranges and flags matter most, and the narrative is
little more than the results laid out as a table.

The report is organised by **specialty**: one section each for clinical
biochemistry, haematology, microbiology and so on, as needed. The EU standard
codes the specialties in SNOMED CT. That suits discrete results, where the
section is a grouping of results, but not reports, whose sections are clinical
headings coded in LOINC. Most of today's NHS Pathology results fit this shape
with little NHS addition.

| | Discrete results | Pathology reports |
|---|---|---|
| **Examples** | Full blood count, urea and electrolytes, a culture and sensitivities | A cancer resection report, a biopsy report |
| **What matters** | The coded values, ranges and flags | The pathologist's narrative and conclusion, with a coded dataset |
| **Sections** | One per **specialty** (coded in SNOMED CT) | Clinical **headings** (coded in LOINC), plus a synoptic report |
| **Covered by the EU standard?** | Yes | No: histopathology is out of scope today |
{:.grid}

#### Structured data in HL7 v2: results alongside the narrative

In Part 1 each section's narrative travelled as its own coded `OBX`. The
structured data travels in the same message, next to the narrative it belongs
to. Most of it already has a place in HL7 v2:

- **The test request** is the order itself: `ORC` and `OBR`, with the reason
  for the test in `OBR-31`. These become the Referral section's entries.
- **The specimen** is the `SPM` segment, which becomes the Specimen section's
  entry.
- **Coded results** are `OBX` segments of type `CWE` or `NM`. They use the
  sub-ID of the section they belong to, one level down: `4.1` to `4.6` are the
  entries of section `4`, the synoptic report.

A receiver that only wants the narrative can ignore the coded `OBX` segments.
A receiver that wants the data reads them, and uses the sub-ID to know which
section they belong to.

**Example 6: the cancer pathology report, narrative and structured data
together (proposed).** Example 3 with the Referral and Specimen sections added,
and the synoptic report's coded results. Each narrative section (`FT`) is
followed by its coded results. The Specimen section's code is local until one
is agreed, and the TNM values are shown as local codes until a code system
(SNOMED CT or UICC) is agreed.

```
MSH|^~\&|LIMS|RBV|RIE|699X0|20261215103000+0000||ORU^R01^ORU_R01|PATH-261215-0006|T|2.5.1|||AL
PID|1||9990000026^^^NHS^NH||SALFORD^Ann^^^^^L||19580722|F
ORC|RE|EPR-26-41022^RBV|H26-04117^RBV||CM
OBR|1|EPR-26-41022^RBV|H26-04117^RBV|60567-5^Comprehensive pathology report panel^LN|||20261210091500+0000|||||||||||||||20261215102500+0000||SP|F||||||C18.0^Malignant neoplasm of caecum^I10
OBX|1|FT|42349-1^Reason for referral^LN|1|Right hemicolectomy for caecal tumour. Histology requested.||||||F|||20261215102500+0000
OBX|2|FT|SPECIMEN^Specimen^L|2|Right hemicolectomy, received in formalin on 10 December.||||||F|||20261215102500+0000
OBX|3|FT|11529-5^Surgical pathology study^LN|3|Surgical pathology||||||F|||20261215102500+0000
OBX|4|FT|22636-5^Clinical history^LN|3.1|Right hemicolectomy for caecal tumour.||||||F|||20261215102500+0000
OBX|5|FT|22633-2^Site of origin^LN|3.2|Caecum, with terminal ileum and appendix.||||||F|||20261215102500+0000
OBX|6|FT|22634-0^Gross description^LN|3.3|Right hemicolectomy, 245 mm long. Ulcerated tumour\.br\in the caecum, 42 mm in maximum dimension.||||||F|||20261215102500+0000
OBX|7|FT|22635-7^Microscopic observation^LN|3.4|Moderately differentiated adenocarcinoma invading\.br\through the muscularis propria into pericolic fat.||||||F|||20261215102500+0000
OBX|8|FT|22637-3^Final diagnosis^LN|3.5|Caecum, right hemicolectomy: adenocarcinoma, pT3 pN0 (0/18).||||||F|||20261215102500+0000
OBX|9|FT|60568-3^Pathology synoptic report^LN|4|Site: Caecum\.br\Histology: Adenocarcinoma\.br\Maximum tumour size: 42 mm\.br\TNM: pT3 pN0||||||F|||20261215102500+0000
OBX|10|CWE|21855-2^Primary site Cancer^LN|4.1|C18.0^Caecum^ICDO3||||||F|||20261215102500+0000
OBX|11|CWE|31205-8^Histology ICD-O-3 Cancer^LN|4.2|8140^Adenocarcinoma, NOS^ICDO3||||||F|||20261215102500+0000
OBX|12|CWE|31206-6^Behavior ICD-O-3 Cancer^LN|4.3|3^Malignant, primary site^ICDO3||||||F|||20261215102500+0000
OBX|13|NM|33728-7^Size.maximum dimension in Tumor^LN|4.4|42|mm^millimetre^UCUM|||||F|||20261215102500+0000
OBX|14|CWE|21899-0^Primary tumor.pathology Cancer^LN|4.5|pT3^pT3^L||||||F|||20261215102500+0000
OBX|15|CWE|21900-6^Regional lymph nodes.pathology Cancer^LN|4.6|pN0^pN0^L||||||F|||20261215102500+0000
OBX|16|FT|48767-8^Annotation comment^LN|5|Discussed at the colorectal MDT on 17 December.||||||F|||20261215102500+0000
OBX|17|ED|1054291000000102^Cellular pathology report^SNM3|6|^application^pdf^Base64^JVBERi0x...||||||F|||20261215102500+0000
SPM|1|H26-04117-A&RBV||119376003^Tissue specimen^SNM3|||65801008^Excision^SNM3|32713005^Cecum structure^SNM3|||||||||20261210091500+0000|20261210143000+0000
```

**Example 7: genomics, a variant alongside the variant table (proposed).** The
same pattern in a genomic report: the Results section's narrative (`4`),
followed by one variant (`4.1`) as the group of coded `OBX` segments already
used in NW Genomics reports.
Only the `OBX` segments are shown.

```
OBX|1|FT|51968-6^Discrete variation analysis overall interpretation^LN|3|EGFR T790M resistance variant detected.||||||F|||20261110160000+0000
OBX|2|FT|69548-6^Genetic variant assessment^LN|4|EGFR c.2369C>T p.(Thr790Met), somatic, variant allele frequency 0.42%||||||F|||20261110160000+0000
OBX|3|CWE|69548-6^Genetic variant assessment^LN|4.1|LA9633-4^Present^LN||||||F|||20261110160000+0000
OBX|4|CWE|48018-6^Gene studied [ID]^LN|4.1|HGNC:3236^EGFR^HGNC||||||F|||20261110160000+0000
OBX|5|CWE|48002-0^Genomic source class [Type]^LN|4.1|LA6684-0^Somatic^LN||||||F|||20261110160000+0000
OBX|6|CWE|48004-6^DNA change (c.HGVS)^LN|4.1|NM_005228.5:c.2369C>T^^HGVS.c||||||F|||20261110160000+0000
OBX|7|CWE|48005-3^Amino acid change (pHGVS)^LN|4.1|NP_005219.2:p.(Thr790Met)^^HGVS.p||||||F|||20261110160000+0000
OBX|8|NM|81258-6^Sample variant allelic frequency [NFr]^LN|4.1|.0042|decimal|||||F|||20261110160000+0000
```

**Discrete results don't change.** A full blood count already travels as
coded `OBX` segments of type `NM`, grouped by the `OBR`. Each becomes an entry
of its specialty's section, and the narrative is generated from them.

| HL7 v2 `ORU_R01` | FHIR Document |
|---|---|
| `ORC`, `OBR` (with `OBR-31`, the reason for the test) | Referral section entries: `ServiceRequest`, and `Condition` for the reason |
| `SPM` | Specimen section entry: `Specimen` |
| A coded `OBX` (`CWE`, `NM`) with a sub-ID under a section (`4.1`) | That section's `entry`: an `Observation` |
| The coded `OBX` segments together, with the `OBR` | The paired `DiagnosticReport` and its `result` list |
| The narrative `OBX` segments (`FT`, `ST`) | `section.text`, as in Part 1 |
{:.grid}

#### What the layers give us

- **The narrative works without the archetypes.** A sender can start with coded
  sections and text (Part 1), and add entries later.
- **The archetypes make the data reusable.** Entries defined once can be reused
  by other reports, by the SPR's Patient Data Manager and by registries such as
  NDRS, without reading the text.
- **Shared archetypes keep reports consistent.** A specimen, a diagnosis or a
  laboratory result means the same thing in every report that uses it.

### Beyond diagnostics: discharge reports and patient summaries

The same pattern of narrative sections, with structured entries attached by
archetypes, applies to clinical documents generally. Two EHDS priority
documents show it well. Both are built on the same Composition as the
diagnostic reports, and both have a results section where those reports
reappear.

#### The EU Hospital Discharge Report

<img style="float:none;display:block;max-width:100%;padding:3px;" src="hdr-archetypes.svg" alt="EU Hospital Discharge Report: each section and the archetypes of its entries"/>
<br clear="all"/>
<p class="figureTitle">EU Hospital Discharge Report: each section and the archetypes of its entries</p>

The [HL7 Europe Hospital Discharge Report](https://build.fhir.org/ig/hl7-eu/hdr/en/StructureDefinition-composition-eu-hdr.html)
(HDR) is a set of LOINC-coded headings covering admission, the stay and
discharge. Every section is optional, but each report must have a discharge
summary or a hospital course. In England, NHS England's Transfer of Care
specifications define discharge summaries as FHIR Documents, but in practice many are still
sent in other formats, such as Kettering XML.

Most sections carry entries: diagnoses and problems (`Condition`), procedures,
devices, medicines, allergies, immunisations and the care plan. Some stay
narrative only: the admission evaluation, discharge summary, hospital course,
synthesis, history and discharge details. These are the clinician's own
account, as the surgical pathology narrative is in a pathology report. The
**significant medical test results** section can carry the diagnostic reports
themselves (`DiagnosticReport`) and their results (`Observation`).

#### The International Patient Summary

> **In progress for the SPR.** A patient summary is believed to be in progress
> for the Single Patient Record. It may follow the international IPS profiles
> rather than the European ones shown here; the two are closely aligned.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="eps-archetypes.svg" alt="EU Patient Summary: each section and the archetypes of its entries"/>
<br clear="all"/>
<p class="figureTitle">EU Patient Summary: each section and the archetypes of its entries</p>

The [HL7 Europe Patient Summary](https://hl7.eu/fhir/eps/) (1.0.0 ballot) is the
European version of the HL7
[International Patient Summary](https://hl7.org/fhir/uv/ips/) (IPS): its
Composition also conforms to the IPS Composition. A patient summary is not a
record of one event, but the essentials anyone treating the patient needs,
especially someone who doesn't know them.

Five sections are required: **problems**, **allergies and intolerances**,
**medication summary**, **history of procedures** and **medical devices**. If
there is nothing to record, the section says so. The rest are optional, from
immunisations and results to advance directives, pregnancy, social and travel
history. As *Diagnostic Reports for Single Patient Record* (Health Interoperability Handbook)
noted, the IPS puts problems before allergies.

Almost every section has entries, so the patient summary leans most towards
structured data. Its **results** section uses the same `DiagnosticReport` and
`Observation` as the diagnostic reports and the discharge report.

#### The same patterns

| Pattern | Diagnostic reports | Hospital Discharge Report | Patient Summary |
|---|---|---|---|
| **What it records** | One test or examination | One hospital stay | The patient's essentials, at any time |
| **Base** | HL7 Europe Imaging or Laboratory Report | HL7 Europe Hospital Discharge Report | HL7 Europe Patient Summary, conforming to the IPS |
| **Sections** | Clinical headings, coded in LOINC | Clinical headings, coded in LOINC | Clinical headings, coded in LOINC |
| **Narrative-only sections** | Surgical pathology headings, comments | Discharge summary, hospital course, synthesis | Few |
| **Structured entries** | Specimen, variants, findings, TNM stage | Diagnoses, procedures, medicines, allergies | Problems, allergies, medicines, procedures, devices |
| **Diagnostic results** | The report itself | Significant medical test results section | Results section |
{:.grid}

The archetypes are shared across documents: a diagnosis is the same `Condition`
in a cancer pathology report, a discharge report and a patient summary, and the
discharge report and patient summary can both include the diagnostic report
itself. That is the point of building every document on the same base and the
same archetypes.

### What this means

- **One pattern for all diagnostic reports, and beyond.** Imaging, pathology
  and genomics reach the SPR the same way: a readable document with standard
  sections, and structured data alongside. Clinicians find the same headings
  whichever organisation sent the report. Discharge reports and patient
  summaries follow the same pattern, and can include the diagnostic reports.
- **Narrative first, structure in steps.** A report can start as readable,
  coded sections and add structured entries as systems allow, as described in
  *Shared Care Records and the SPR* (Health Interoperability Handbook).
  The Composition doesn't change; more of its sections carry data.
- **The narrative needs to arrive in sections.** Today's HL7 v2 reports carry
  the narrative as one PDF or as lines of text. Sending the same text with each
  section coded (`FT` or `ST`, one section per `OBX`) lets each section fill the
  Composition directly.
- **Most of it exists already.** The EU standards are written and openly
  published. The NHS adapts them rather than starting again, and stays aligned
  with our European partners.
- **Two gaps need NHS work.** Histopathology and genomics are outside the
  current EU laboratory standard. The Cancer Pathology Report proof of concept
  and the NW Genomics Genomic Report show how they could be filled, ideally in a
  way the NHS can offer back to HL7 Europe.
- **The content comes from the running line.** Every section is filled from data
  that already travels the network: the order, the specimen, the results and
  the attested report. The better that data is coded on the way
 , the less work at the depot gate.
- **Imaging is the least settled.** NIR has the infrastructure, but its
  current work is on sharing images through the NRL. The report format is still
  to be specified.
- **The standards are still moving.** The imaging standard is at ballot and the
  laboratory standard is a continuous build. The detail in the diagrams may
  change; the shape is unlikely to.

### Worked examples

Notebooks that work through this chapter's ideas, shown with their saved outputs:

- [Notebook 06: From FHIR Messages to an EU Laboratory Report FHIR Document](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/06-eu-laboratory-report-fhir-document.html)
- [Pathology notebook 02: From a FHIR Message to the FHIR Document for the NHS England Pathology Reporting API](https://github.com/KevinMayfield/PathologyAndLaboratory/blob/main/notebooks/02-fhir-message-to-fhir-document.ipynb), from the [Pathology and Laboratory guide](https://kevinmayfield.github.io/PathologyAndLaboratory/): the document NHS England stores in Patient Data Manager

### Further reading

- [Informatics and Implementation Models: Compositions, the record as documents](InformaticsModels.html#compositions-the-record-as-documents)
- *Shared Care Records and the SPR* (Health Interoperability Handbook), including the Composition wagon
- *A Genomic Clinical Repository* (Health Interoperability Handbook)
- UGR Delivery
- [HL7 Europe Imaging Report](https://hl7.eu/fhir/imaging/1.0.0-ballot/en/index.html) (1.0.0 ballot)
- [HL7 Europe Laboratory Report](https://build.fhir.org/ig/hl7-eu/laboratory/) (continuous build)
- [Cancer Pathology Report](https://kevinmayfield.github.io/CancerPathologyReport/en/) (proof of concept)
- [NW Genomics Composition Genomic Report](StructureDefinition-Composition-GenomicReport.html)
- [HL7 Genomics Reporting](https://hl7.org/fhir/uv/genomics-reporting/)
- [HL7 Europe Hospital Discharge Report](https://build.fhir.org/ig/hl7-eu/hdr/en/)
- [HL7 Europe Patient Summary](https://hl7.eu/fhir/eps/) (1.0.0 ballot) and the [HL7 International Patient Summary](https://hl7.org/fhir/uv/ips/)
- [European Health Data Space (EHDS)](https://health.ec.europa.eu/ehealth-digital-health-and-care/european-health-data-space-regulation-ehds_en)
