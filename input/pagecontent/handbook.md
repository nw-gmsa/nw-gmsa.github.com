The guidance behind this Implementation Guide is in the
**[Health Interoperability Handbook](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/)**. It explains how diagnostic orders, specimens,
reports and results move between NHS Trusts, laboratories, regional services and national services,
drawn from the work of NW Genomics: the process models, the integration patterns used by the Regional
Integration Engine, the core data model, events and routing, APIs, and the issues found along the way.

This IG holds the specifications: the profiles, interactions and examples. The handbook holds the
reasoning and the patterns. Each chapter starts with a railway analogy that anyone can follow, then moves
into the engineering.

The handbook's [worked-example notebooks](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/README.html) build and check the
messages, documents and resources described in this IG. Its source is on [GitHub](https://github.com/KevinMayfield/HealthInteroperabilityHandbook).


### Part 1: Foundations

*For: Everyone, and especially business analysts: read these first.*

| Chapter | Title | What it covers |
|---|---|---|
| 0 | [Introduction: Interoperability, the Hard Parts](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/00-Introduction.html) | The NHS as a system of systems: four levels of scope, the system types in each care setting, organisations joined by communication that is often not defined, and the types of interoperability (software engineering, data engineering, EHR standards). Then avoiding snake oil and evangelism: why the golden record (openEHR or FHIR, profiles or Compositions) quickly fails and tends to be an analytic data platform rather than an operational record (as is FDP), and the three patterns real architectures are built from: pipes and filters with queues, topics and publish-subscribe, and APIs, with openEHR and FHIR profiles as the data contracts for every exchange. The Composition comes last |
| 1 | [Building a Diagnostic Rail Network](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/01-DiagnosticRailNetwork.html) | The rail network analogy used throughout the handbook: track gauge, locomotives and wagons, station announcements, depots and yards |
| 2 | [Health Infrastructure / Distributed Software](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/02-DistributedIntegrationPatterns.html) | Draft. The hidden infrastructure, the journey from one infrastructure pattern to the next (Gall's law), and which shared care records adopted which pattern. Follows on from the introduction: inside each level NHS systems are distributed across: care settings (GP practice, NHS Trust), the Integrated Care System (shared care records, and shared RIS, PACS and LIMS as an emerging structure), the region (genomics), and national NHS England services (care directory services, e-RS and EPS). The health standards at each level: HL7 v2 and FHIR APIs, then IHE XDS and LTW, then IHE XCA and mCSD |
| 3 | [The Clinical Process (ADPIE)](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/03-ClinicalProcess.html) | Two up: the patient and the practitioner. For business analysts and developers: own task, one up, two up (and the discharge notification example); the clinical process every practitioner follows (Assessment, Diagnosis, Plan, Implement, Evaluate, from the nursing process); a cancer journey (Macmillan's Diagnosis, Treatment and After Treatment) as a patient and carer focused example; diagnostic testing as a supporting workflow inside it; referral; and what is shared when a patient is in many practitioners' cycles |
| 4 | [Clinical Pathways](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/04-ClinicalPathways.html) | One up: pathways join practitioners into a health system. Clinical pathways from NICE, GIRFT and the national screening programmes as source material; reading a pathway into actors, hand-offs, decisions and timings; a bowel cancer pathway built up one step at a time (FIT, and a result message that outlived its test, the diagnostic pathway, a NICE DG27 reflex order, genetic counselling across regions, the MDT, treatment and after treatment), ending in the reusable patterns it reveals; the same bricks at scale; why software supports pathways rather than data exchanges |
| 5 | [Analysis Patterns](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/05-ProcessModels.html) | Our own task: the software and data architecture. Recurring shapes in the analysis of diagnostic testing. Ubiquitous Language, Subdomain and Bounded Context, and the Big Ball of Mud and Boil the Ocean anti-patterns; five subdomains standardised by IHE and HL7 (orders and reports, patient administration, document sharing, data access, care plan coordination); the 28-day colorectal pathway drawn as an architecture;  then orders and reports: who orders, who accepts, who reports, and how each report finds its way back. IHE LTW loops, order types, reflex orders, tests ordered together, unsolicited reports, the aggregate, national services and FHIR Workflow |
| 6 | [Delivery](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/06-Delivery.html) | How the analysis in chapters 3 to 5 becomes delivery: preparation as battle procedure and waterfall's analysis stages, so projects don't jump straight to technology; recording the why, with a decision record template; the split into software engineering (Parts 2 and 3), data engineering (Part 4) and health informatics (Part 5); why we recommend the IHE process; NHS delivery as a Big Ball of Mud with no cross-organisation owner; and a standards delivery chain for cancer as a worked example |
{:.grid}

### Part 2: Workflow / Enterprise Integration: orders, reports and closed loops

*For: Integration engineers, LIMS and EPR suppliers, laboratory and service managers.*

| Chapter | Title | What it covers |
|---|---|---|
| 7 | [Health Enterprise Integration Patterns](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/07-ImplementationPatterns.html) | One exchange for regional diagnostics, the Regional Orchestration Exchange (ROX): connect each system once, then reach every partner. The ROX as an intermediary, its Order Switch and Results Switch, its own patterns (channel, translator, gateway, enrichment, wire tap) and its use cases, with a list of all fifteen patterns |
| 8 | [Core Data Model](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/08-CoreDataModel.html) | What each message carries: the Patient (`PID`), Encounter (`PV1`), Service Request (`ORC`, `OBR`) and Diagnostic Report (`OBR`, `OBX`) wagons in HL7 v2 and FHIR, the data contract, the canonical model, and back- and forward porting |
| 9 | [Events and Message Patterns: Station Announcements](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/09-EventNotifications.html) | Three kinds of message (command, event, document); refactoring document messages into events and FHIR REST APIs; what NHS England is doing, and whether regions could go first; agreed workflow events (accepted, received, cancelled, final); the Event Message and Publish-Subscribe patterns; MNS; one event model carried several ways |
| 10 | [Directory Services, Routing and Subscriptions: Which Station Takes Which Train](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/10-DirectoryServicesAndRouting.html) | A directory of which lab accepts which test, and routing that uses it to send each order to the right lab automatically: the Content-Based Router, Message Dispatcher, Message Filter, System of Systems, Messaging Bridge, Dynamic Discovery and Gossip patterns, and the integration adaptor (a micro ROX in a Trust). Then topic-based subscriptions, where the receiver chooses what it hears (journey alerts), with specimen tracking and regional management information examples |
| 11 | [Specimen Tracking with GS1: Tracking the Wagons](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/11-TrackingTheWagons.html) | Following physical specimens from hospital to hub to lab with GS1 barcodes, location numbers and EPCIS tracking events |
| 12 | [Enterprise Integration Infrastructure](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/12-EnterpriseIntegrationInfrastructure.html) | The workflow infrastructure the NHS builds, buys and runs: the Trust Integration Engine (Message Broker), the Topics Broker (Pub/Sub) and the Regional Orchestration Exchange, each as a hexagonal architecture |
{:.grid}

### Part 3: Data and document sharing

*For: Shared care record and HIE teams, ICS and national architects, and anyone securing APIs.*

| Chapter | Title | What it covers |
|---|---|---|
| 13 | [API Implementation Patterns](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/13-APIImplementationPatterns.html) | Sharing persisted data and documents through APIs: the REST API (EU Health Data API, IHE MHD), the API Gateway and API Composition, with the National Imaging Registry and radiology consumer use cases |
| 14 | [Regional Shared Care Records and the Single Patient Record: Reports at the Depot](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/14-SharedCareRecordsAndSPR.html) | Sending diagnostic reports to regional shared care records and the NHS Single Patient Record, including the Unified Genomic Record: message trains marshalled into document trains (PDF, HTML, structured), and the Composition wagon |
| 15 | [A Genomic Clinical Repository: The Rail Yard](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/15-GenomicClinicalRepository.html) | The FHIR Repository every order and report is copied into, message enrichment of attested reports with stored results, REST access following the EU Health Data API, how it goes deeper than the SPR's Patient Data Manager, and why it is operational, not analytical |
| 16 | [EU Reports and the NHS England Single Patient Record](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/16-EUReportsAndSPR.html) | An executive view of imaging (NIR), pathology (NHS Pathology) and genomic (UGR) reports sent to the SPR as FHIR Documents, following the HL7 Europe Imaging and Laboratory Report standards, found through the NRL with their data in PDM; the models behind them are in chapter 26, and the discharge report and patient summary in chapter 27 |
| 17 | [Security Considerations](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/17-SecurityConsiderations.html) | Encryption, authentication, OAuth2 authorisation (IHE IUA), scopes, audit logging (IHE BALP) and consent |
| 18 | [Document and Data Sharing Infrastructure](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/18-DocumentAndDataSharingInfrastructure.html) | The sharing infrastructure: Enterprise Document Sharing (IHE XDS, MHD), Cross-Community Document Sharing (XCA, Scatter-Gather) and the Health Information Exchange (the EHR, a Master Patient Index, federated or a Centralised Clinical Repository) |
{:.grid}

### Part 4: Data engineering: from messages to data

*For: Data engineers, analysts, performance and commissioning teams, researchers, and the software engineers whose systems feed them.*

| Chapter | Title | What it covers |
|---|---|---|
| 19 | [Data Engineering: Domains, Contracts and APIs on the Railway](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/19-DataEngineering.html) | For data engineers: the earlier parts' messages, events and APIs in ETL terms; Domain Driven Design and data mesh as the same domain approach; FHIR profiles as data contracts; the NHS Data Dictionary as the common root; data and document APIs as the main link |
| 20 | [Data Engineering Patterns: Domains, Products and Contracts](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/20-DataEngineeringPatterns.html) | The four data mesh principles as patterns, and their link to Domain Driven Design: Domain Ownership; Data as a Product, with FHIR profiles as openly published data contracts; Self-Serve Data Platform (the ROX, repositories, terminology services and the IG toolchain); Federated Computational Governance (UK Core, the NHS Data Dictionary and regional IGs, enforced by validation) |
| 21 | [Data Pipeline Patterns: Loading the Wagons](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/21-DataPipelines.html) | Six ways data moves into a store: ETL, Change Data Capture, Messaging, Event Streaming, Document assembly, and Query as the alternative to copying. Then files loaded onto the network's wagons: extract, map, validate against the profile, load. Worked examples: an order from a CSV, test results from a VCF, and the Test Directory CodeSystems |
| 22 | [From Free Text to Coded Data: Labelling the Wagons](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/22-StructuredData.html) | Why coded data is where the two sides depend on each other: structuring free-text cytogenetics, SNOMED CT to HPO, and a coded genomic outcome back onto the EPR problem list |
| 23 | [Terminology Patterns: Translating Codes and Units](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/23-TerminologyPatterns.html) | Six patterns, simplest first: Lookup Table (local codes to SNOMED CT, LOINC and UCUM); Value Set (which standard codes a field may carry); Concept Map (shared maps, such as standard codes to the MDS); Terminology Service (IHE SVCM `ITI-101`); External Terminology Service (`ITI-99`); and AI-Assisted Mapping for building the maps. Use cases: NPEx and SNOMED CT PaLM, GM Pathology and Snoflake; and where national bodies can reduce technical debt. A specimen type, a tumour cell content Observation and its UCUM unit as examples, simplest pattern first |
| 24 | [Monitoring Network Performance: Data Engineering with NDRS, FDP and OMOP](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/24-MonitoringNetworkPerformance.html) | Monitoring turnaround from copies of the network's traffic, and the downstream registries and data platforms that reuse its data |
{:.grid}

### Part 5: Informatics: EHR standards and issues for NHS England

*For: Clinical informaticians, business analysts, application developers, architects and NHS England.*

| Chapter | Title | What it covers |
|---|---|---|
| 25 | [Informatics Models](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/25-InformaticsModels.html) | Two kinds of model for the same data: informatics models (compositions, archetypes and templates, logical models, and the spreadsheets BAs and project staff use) and implementation models (HL7 v2, FHIR profiles, Questionnaires, APIs), joined by a logical model mapped to each |
| 26 | [Diagnostic Informatics Models: Pathology, Genomics and Imaging](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/26-OrderEntryForm.html) | The three informatics models of a diagnostic test, for pathology, genomics and imaging: the order entry form (template), from paper forms that travel with the specimen to FHIR Questionnaires and openEHR templates, pre-populated and extracted into the wagons, with imaging requests built around IR(ME)R justification; the results (archetypes); and the report (composition), its narrative sections and structured entries, and how both travel in HL7 v2 |
| 27 | [Health Record Informatics Models: Patient Summary and Discharge Report](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/27-HealthRecordModels.html) | The patient record in the same three informatics models as a diagnostic test: capture (templates), with a discharge report written at the end of a stay and a patient summary assembled from the record; the shared entries (archetypes), including the diagnostic reports in the results sections; and the EU Hospital Discharge Report and International Patient Summary (compositions) |
| 28 | [Cancer Record Informatics Models: the Start of an Analysis](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/28-CancerRecordModels.html) | A cancer record as the start of an analysis: mCODE's groups re-cut by the bounded context that owns each item, with one operational plane model per context and archetypes as data products |
| 29 | [Informatics Issues for NHS England](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/29-InformaticsIssues.html) | Issues found along the clinical pathway and across NHS England services, with recommendations, written for discussion with NHS England |
{:.grid}

### Annexes

*Reference material.*

| Annex | Title | What it covers |
|---|---|---|
| A | [Identifiers and Codes, the Links Between the Models](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/AnnexA-IdentifiersAndCodes.html) | How HL7 v2, the NW Genomics and Interweave FHIR IGs, GP Connect and the NHS FDP Canonical Data Model hold the key identifiers (NHS Number, MRN, spell, placer and filler, accession, UBRN, PPID, ODS) and national code systems: the join keys between operational and analytic models |
| B | [The NHS FDP Canonical Data Model and the Upstream Operational Models](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/AnnexB-FDPCanonicalDataModel.html) | Which Canonical Data Model (the FDP CDM and NHS England's DAPB4121), the operational and data engineering models beneath a national standard, and a comparison of the NW Genomics and Interweave (YHCR) FHIR IGs, GP Connect and the FDP CDM by FHIR module |
| C | [NW Genomics Interoperability, an Illustrative Example](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/AnnexC-NWGenomicsDataProducts.html) | An illustrative example (draft) for a general audience, then engineers: NW Genomics as a bounded context inside MFT; the basic data flows through the message broker (the RIE); its data products, following the cancer record model; the operational data platform; adding GOMS; shared care records; and publishing to the UGR and SPR |
{:.grid}
