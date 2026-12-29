<div class="alert alert-info" role="alert">
This page is published from Chapter 11: API Implementation Patterns of the Health Interoperability Handbook.
Edit the handbook, not this page.
</div>

Diagnostic API Patterns are how the data and documents the RIE persists are shared with other systems:
the FHIR RESTful API, the API Gateway in front of it, and API Composition across several systems. The
messaging patterns that move orders and reports are in [Diagnostic Integration Patterns](exchange.html).

### How it works: three API patterns

#### 1. REST API: share persisted data as resources

The [FHIR RESTful API](https://hl7.org/fhir/R4/http.html) is the main use of FHIR as an integration
pattern. In messaging, the sender pushes each message to its recipients. With a REST API, the data stays
where it is persisted, and each consumer reads or searches it when it needs it. The API is resource
based: each report, result and specimen is a resource (`DiagnosticReport`, `Observation`, `Specimen`)
with its own address.

At present we use the pattern to share persisted data, not to populate it. Orders and reports still reach
each system by messaging ([Diagnostic Integration Patterns](exchange.html)). The REST API makes what has been stored available to others.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-rest-api.svg" alt="REST API: persisted data shared as resources"/>
<br clear="all"/>
<p class="figureTitle">REST API: persisted data shared as resources</p>

- **What we mean.** EPRs and LIMS adopting the
  [HL7 Europe Health Data API](https://hl7.eu/fhir/health-data-api/1.0.0-ballot/en/) and the European
  Health Data Space (EHDS) data model. Any consumer, such as another EPR, a shared care record, decision
  support or the RIE's [Content Enricher](exchange.html#5-message-enrichment-narrative-and-structured-results-in-one-report),
  then reads the data in the same way, whoever the supplier is.
- **The alternative.** Adopting the [US Core](https://hl7.org/fhir/us/core/) APIs and their data model,
  instead of the EU standards. Some EPR suppliers already provide APIs of this kind.
- **Where NW Genomics is.** The NW LIMS don't have a FHIR API. The RIE populates a FHIR Repository from
  their messages, and the FHIR Repository provides the API for them. It follows the EU Health Data and
  Document API. Our FHIR resources, and our HL7 v2 segments, use EU Core and the EU Laboratory Report as
  the core of our [Canonical Data Model](exchange.html#6-canonical-data-model-the-reason-the-other-patterns-stay-simple).

**Documents are resources too.** Reports shared as documents, such as PDFs and FHIR Documents, use the
same RESTful approach, following [IHE MHD](https://profiles.ihe.net/ITI/MHD/) and the EU Health Document
API. The consumer works in two steps:

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-rest-api-documents.svg" alt="REST API for documents: DocumentReference and the document"/>
<br clear="all"/>
<p class="figureTitle">REST API for documents: DocumentReference and the document</p>

1. It searches a Document Registry for the patient's `DocumentReference`s (IHE Find Document References
   [ITI-67]). The registry can be national, the National Record Locator (NRL), or regional, such as an
   IHE XDS or MHD shared care record.
2. It follows the attachment URL in the chosen `DocumentReference` and retrieves the document from the
   Document Repository (IHE Retrieve Document [ITI-68]). The same API returns a PDF or a FHIR Document.

So one API covers both structured data and documents, and the consumer doesn't need a different
interface for each kind of report.

[Event Messages](exchange.html#10-event-message-notify-dont-send-the-document) build on this pattern: an event says
what has changed, and the REST API is where the receiver reads it. The [GOMS](exchange.html#goms-national-order-entry)
and [Single Patient Record (UGR)](exchange.html#single-patient-record-ugr) use cases share their orders and reports in the same way.

#### 2. API Gateway: one front door for the APIs behind it

An [API Gateway](https://microservices.io/patterns/apigateway.html) is the single entry point for the
APIs behind it. It does the work every API would otherwise repeat, before passing each request to the
API that serves it:

- **Authentication:** who is calling, for example OAuth2, IHE IUA or signed JWT.
- **Rate limiting:** how often each client may call.
- **Access restrictions:** what the caller may see, often with a
  [Message Filter](exchange.html#13-message-filter-only-what-each-recipient-should-receive) applying role-based access.
- **Audit:** a [Wire Tap](exchange.html#12-wire-tap-an-audit-record-of-every-exchange) recording each request.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-api-gateway.svg" alt="API Gateway: one front door for the APIs behind it"/>
<br clear="all"/>
<p class="figureTitle">API Gateway: one front door for the APIs behind it</p>

It is the API counterpart of the
[Messaging Gateway](exchange.html#4-messaging-gateway-one-way-to-reach-every-external-api): the Messaging Gateway is
how the RIE reaches other systems' APIs, and the API Gateway is how other systems reach ours. Examples in
this guide are the gateway in front of the [National Imaging Registry](#radiology-national-imaging-registry),
and the NE&Y API Gateway, a FHIR facade that restricts access to the Genomic Archive and Communication
System (GACS). 

#### 3. API Composition: one call, many systems, one result

[API Composition](https://microservices.io/patterns/data/api-composition.html) turns one API call into
calls to several systems, and aggregates their results into one result. It is the API form of the
[Scatter-Gather](https://www.enterpriseintegrationpatterns.com/patterns/messaging/BroadcastAggregate.html)
pattern.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-api-composition.svg" alt="API Composition: one call, many systems, one result"/>
<br clear="all"/>
<p class="figureTitle">API Composition: one call, many systems, one result</p>

The client makes one call and doesn't need to know which systems hold the data. Two examples:

- **The [National Imaging Registry](#radiology-national-imaging-registry):** one query to NIR is
  forwarded to each imaging network, and the results come back as one list.
- **The Yorkshire and Humber Care Record (YHCR, Interweave):** data providers publish `DocumentReference`
  metadata, and a regional FHIR Aggregator answers each query from all of them.

The results are only as complete as the systems that answer: if one is slow or unavailable, the
API either waits, or returns what it has and says so.

### Use cases

#### Radiology: National Imaging Registry

NHS England's
[National Imaging Registry (NIR) API](https://digital.nhs.uk/developer/api-catalogue/national-imaging-registry-api)
lets authorised systems view a patient's imaging history, including examinations, diagnostic reports and
imaging studies, for direct care. It is federated: one query to NIR is forwarded to the imaging networks,
and the results come back as one list.

This is the [REST API](#1-rest-api-share-persisted-data-as-resources) pattern applied to imaging. At
present NIR's client interactions are XML based, and we use their REST equivalents. So an
[integration adaptor](exchange.html#integration-adaptor-a-micro-rie) sits in front of NIR. Its API Gateway, like a
[Messaging Gateway](exchange.html#4-messaging-gateway-one-way-to-reach-every-external-api), gives clients the EU Health Document and Data APIs over REST. Clients use the same API as for any other
document or data source, and don't need to know how the gateway reaches NIR. Behind the gateway, it calls
NIR's IHE interactions: Cross Gateway Query [ITI-38], Cross Gateway Retrieve [ITI-39] and Cross Gateway
Retrieve Imaging Document Set [RAD-75].

In the same adaptor, a [Wire Tap](exchange.html#12-wire-tap-an-audit-record-of-every-exchange) records each query in the Audit Record
Repository, so we can say who looked at which patient's imaging. NIR audits the same queries on its
own side.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-nir.svg" alt="National Imaging Registry behind an API Gateway"/>
<br clear="all"/>
<p class="figureTitle">National Imaging Registry behind an API Gateway</p>

#### Radiology consumer: imaging and genomic reports together

A radiology system, such as Sectra PACS, can show a patient's genomic reports alongside their imaging,
using IHE document sharing on both sides:

- **Radiology reports and images** come from NIR, through the IHE interactions it already supports:
  Cross Gateway Query [ITI-38] and Cross Gateway Retrieve [ITI-39] for reports, and Cross Gateway
  Retrieve Imaging Document Set [RAD-75] for images.
- **Genomic reports** come from the RIE, through its IHE MHD API, the EU Health Document API: Find
  Document References [ITI-67] and Retrieve Document [ITI-68]. The reports are held in the FHIR
  Repository (see [REST API](#1-rest-api-share-persisted-data-as-resources)).
  A [Wire Tap](exchange.html#12-wire-tap-an-audit-record-of-every-exchange) records each access as an IHE BALP
  `AuditEvent` in the Audit Record Repository, so we can say who looked at which patient's genomic
  report.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="rie-uc-radiology-consumer.svg" alt="A radiology consumer retrieving imaging and genomic reports"/>
<br clear="all"/>
<p class="figureTitle">A radiology consumer retrieving imaging and genomic reports</p>

Both are standard IHE document sharing profiles, so the radiology supplier needs no new kind of
interface: it finds and retrieves documents in the same way, whichever service holds them.

### Summary

| Need | How the RIE meets it |
|---|---|
| Share stored orders, reports and results with any system | REST API: the HL7 Europe Health Data API and the EHDS model (or US Core); for the NW LIMS, provided by the FHIR Repository |
| One secure front door for many APIs | API Gateway: authentication, rate limiting, role-based access (Message Filter) and audit (Wire Tap) |
| One query across many systems | API Composition, for example NIR across the imaging networks |
{:.grid}

### Worked examples

Notebooks that work through this chapter's ideas, shown with their saved outputs:

- [Notebook 01: FHIR search basics: querying a FHIR repository](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/01-fhir-search-basics.html)
- [Notebook 16: PractitionerRole: one resource built in five stacks](https://kevinmayfield.github.io/HealthInteroperabilityHandbook/notebooks/16-practitionerrole-across-languages.html)
