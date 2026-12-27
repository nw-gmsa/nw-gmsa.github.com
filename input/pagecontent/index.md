### Overview

Diagnostic testing is essential to modern clinical care, offering objective information that supports decision-making at every stage of a patient’s journey—from initial evaluation to long-term monitoring and assessment of outcomes.

Genomic diagnostic testing contributes to this process by examining a patient’s DNA or RNA to detect genetic variations that influence disease susceptibility, diagnosis, treatment choices, and prognosis. By delivering highly specific and personalised insights, genomic testing improves the accuracy and effectiveness of clinical management.

```mermaid
graph LR

placerS["Order Placer<br/>(EHR)"]

subgraph OrderFiller 
  LaboratoryWorkflow
  CDS[Decision Support]
  report["Final Clinical Review and Reporting<br/>(LIMS iGene)"]
  LaboratoryWorkflow --> |Genomic Test Results<br/>Laboratory Analyte Result| report
  LaboratoryWorkflow --> |GA4GH?| CDS  
  CDS --> |"Genomic Test Results<br/>HL7 Genomic Report<br/>(and LRI)"| report
end
placer["Order Placer<br/>(EHR)"]

placerS --> |Genomic Order| LaboratoryWorkflow

report --> |Genomic Report| placer  

placer -->  Act[Patient Care<br/>Act on Genomic Results]

  classDef green fill:#D5E8D4;
  class placer,placerS green
```

A Genomic Order is initiated by the Order Placer (EHR) and sent to the Order Filler, where the Laboratory Workflow manages the test process. Laboratory analyte results are generated and may be combined with Decision Support, including GA4GH-based inputs, to aid interpretation. The resulting Test Results are represented as an HL7 Genomic Report (and LRI) and reviewed during Final Clinical Review and Reporting (LIMS iGene). A validated Genomic Report is then returned to the Order Placer (EHR), enabling clinicians to Act on Genomic Results in patient care.

<!--
<img style="padding:3px;width:80%;" src="NWGenomicsOverview.png" alt="NW Genomics Overview"/>
<br clear="all">

<img style="padding:3px;width:80%;" src="NWGenomicsTechnicalOverview.png" alt="NW Genomics Technical Overview"/>
<br clear="all">
-->

NHS North West Genomics is a new regional NHS service that consolidates clinical genomic testing across the North West of England. Although the service is delivered regionally, it also processes genomic test requests from across the UK. The service is hosted by Manchester University NHS Foundation Trust.

As part of the service transition, existing systems for electronic test ordering and reporting will be enhanced through the introduction of a Regional Orchestration Engine (ROE) and a Genomic Data Platform. These components enable seamless data exchange between local clinical systems and regional genomic laboratory services.


<img style="padding:3px;width:80%;" src="GACS.png" alt="NW Genomics GACS Interoperability Platform"/>
<br clear="all">


### How to Read this IG

```mermaid
graph TD 

User[<b>User Requirements</b> <br/><br/> Clinical Workflow<br/>Patient Pathway]
IHE[<b>Analysis & Design</b>]
HL7["<b>Interfaces - Vol 2</b> <br/><br/> HL7 FHIR REST API, V2 Messages, FHIR Operations (GA4GH/GACS) and FHIR Workflow"]
Data["<b>Data Models and Domain Archetypes - Vol 3</b> <br/><br/> PRSB, GA4GH, English NHS (and suppliers), NHS England, HL7, openEHR, etc"]
Artefacts["<b>Events, Artefacts & Entities  - Vol 4</b>  <br/><br/>EHDS plus NHS England Canonical Data Model (CDM)"] 
Share[<b>Data and Document Sharing - Vol 1</b><br/><br/>EURIDICE]
Message[<b>Workflow Data Exchange - Vol 1</b><br/><br/>IHE LTW and ILW]
API[<b>API Security - Vol 1</b><br/><br/>Consent, Authorisation, Authentication, Access Control and Audits<br/>SMART-on-FHIR,IHE BALP, PCF & IUA]

User --> IHE
IHE -->  Share
IHE --> Message
IHE --> API
Share --> HL7
Message --> HL7
API --> |Secures| HL7
IHE --> Data
Data --> Artefacts
Artefacts --> |Data Contracts| HL7

    classDef pink fill:#F8CECC;
    classDef blue fill:#DAE8FC;
    classDef purple fill:#E1D5E7;

    class Data,Artefacts blue;
    class HL7 pink;
    class IHE,Message,Share,API purple;
```

<table >
  <thead>
    <tr>
      <th></th>
      <th>Menu Item</th>
      <th>Description</th>
      <th>Audience</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td style="background-color: #E1D5E7">&nbsp;&nbsp;</td>
      <td>Analysis and Design (Volume 1)</td>
      <td>Description of the processes and corresponding technical frameworks</td>
      <td>General (Users, Enterprise Architects, Business Analysts, and Staff Software Engineers)</td>
    </tr>
    <tr>
      <td style="background-color: #F8CECC">&nbsp;&nbsp;</td>
      <td>Interfaces (Volume 2)</td>
      <td>Description of the processes and corresponding technical frameworks (HL7 v2 and FHIR Interactions)</td>
      <td>Technical Design (Developer)</td>
    </tr>
    <tr>
      <td style="background-color: #DAE8FC">&nbsp;&nbsp;</td>
      <td>Data Models (Volume 3)</td>
      <td>NHS North West Forms, Templates, Reports, and Compositions</td>
      <td>Data Modeling (Clinical Informatics and Business Analysts)</td>
    </tr>
    <tr>
      <td style="background-color: #DAE8FC">&nbsp;&nbsp;</td>
      <td>Artefacts (Volume 4)</td>
      <td>NHS North West Common Data Models</td>
      <td>Data Modeling (Data Engineering)</td>
    </tr>
    <tr>
      <td style="background-color: #F8CECC">&nbsp;&nbsp;</td>
      <td>Development</td>
      <td>Testing, Suppport and Architecture</td>
      <td>Technical (Developer)</td>
    </tr>
  </tbody>
</table>


| Diagnostic Process              | <span style="background-color: #E1D5E7">Analysis and Design</span> | <span style="background-color: #F8CECC">Interfaces</span>                                                                               | <span style="background-color: #DAE8FC">Domain Archetype</span>                                                                                                                                                                                | 
|---------------------------------|--------------------------------------------------------------------|------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| <b>Test Workflow Management</b> | [Laboratory Testing Workflow (LTW)](LTW.html)                      | [FHIR Workflow](https://hl7.org/fhir/R4/workflow.html) LAB-4 and LAB-5                   | [Work Order](StructureDefinition-WorkOrder.html) <br/> [Laboratory Analyte Result](StructureDefinition-LaboratoryAnalyteResult.html)                                                            | 
| <b>Laboratory Order</b>         | [Laboratory Testing Workflow (LTW)](LTW.html)                      | [Message Exchange [MQ]](MQ.html) LAB-1                                                   | [North West Genomics Test Order](StructureDefinition-ServiceRequest.html)                                                                                                                           |                              
|                                 | [Health Data API (HIE/EURDICE)](HIE.html)                          | [Resource Access [IPA/QEDm]](QEDm.html)                                                  |                                                                                                                                                                                                 |                                                     
|                                 | [Inter Laboratory Workflow (ILW)](ILW.html)                        | [Message Exchange [MQ]](MQ.html)                                                         |                                                                                                                                                                                                 |
| <b>Laboratory Report</b>        | [Laboratory Testing Workflow (LTW)](LTW.html)                      | [Message Exchange [MQ]](MQ.html) LAB-3 <br/> [Document Exchange [MHD]](MHD.html) MDM_T02 | [North West Genomics Test Report](StructureDefinition-GenomicTestReport.html)                                                                                                                         | 
|                                 | [Health Data API (HIE/EURDICE)](HIE.html)                          | [Resource Access [IPA/QEDm]](QEDm.html)                                                  |                                                                                                                                                                                                 | 
|                                 | [Health Data API (HIE/EURDICE)](HIE.html)                          | [Document Exchange [MHD]](MHD.html) ITI-67 ITI-68                                        | [DocumentReference[MHD]/Document Entry[XDS]](StructureDefinition-DocumentReference.html)<br/> plus Future - FHIR Document [HL7 Europe Laboratory Report](https://hl7.eu/fhir/laboratory/2.0.0/) | 
| <b>Specimen Collection</b>      | Future - IHE Specimen Event Tracking (SET)                         | [Resource Access [IPA/QEDm]](QEDm.html)                                                  |                                                                                                                                                                                                 |                                                  
| API Security                    | [API Security](api-security.html)                                  | [Authorisation [IUA]](IUA.html) OAuth2                                                   |                                                                                                                                                                                                 |                                                                                               
{:.grid}

### Use Cases

Real-world scenarios this IG is built against, each linking to the relevant
Analysis and Design (Volume 1) and Data Model (Volume 3) material plus its own
worked-example page - see the **Use Cases** menu for the full list.

| Use Case                                                | Use Case Page                                                                        | Analysis and Design (Volume 1)                                                | Data Model (Volume 3)                                                                                                    |
|----------------------------------------------------------|-----------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------|
| Distributed WGS (dWGS)                                  | [dWGS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/dWGS.md)                                                                    | [ILW - Sub-orders LAB-35/LAB-36](ILW.html#sub-orders-lab-35-and-lab-36) / [Whole Genome Sequencing](ExampleScenario-WholeGenomeSequencing.html) | [dWGS Ask At Order Entry](Questionnaire-dWGSAskAtOrderEntry.html) under [Genomic Test Order](StructureDefinition-GenomicTestOrder.html); full manifest at [dWGS Sub-Order Manifest](Questionnaire-dWGSSubOrder.html)                        |
| Histocompatibility and Immunogenetics                   | [Histocompatibility and Immunogenetics](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/HistocompatibilityAndImmunogenetics.md)    | [LTW - LAB-1 Process Flow](LTW.html#lab-1-process-flow) / [LAB-3 Process Flow](LTW.html#lab-3-process-flow) | [HLA Tests - Transplant](Questionnaire-HLATestsTransplantAskAtOrderEntry.html) / [Chimerism Test Additional Ask At Order Entry Questions](Questionnaire-ChimerismTestAdditionalAskAtOrderQuestions.html) under [Genomic Test Order](StructureDefinition-GenomicTestOrder.html#order-entry-questions) / [Chimerism Result Panel](Questionnaire-ChimerismResultPanel.html) under [Genomic Test Report](StructureDefinition-GenomicTestReport.html) |
| BCR-ABL Monitoring (Cepheid ASTM to iGene)              | [BCR-ABL Monitoring](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/BCRABLMonitoring.md)                                          | [LTW - Test Results Management (LAB-5)](LTW.html#test-results-management-lab-5) | [BCR-ABL Result Panel](Questionnaire-BCRABLResultPanel.html) under [Laboratory Analyte Result](StructureDefinition-LaboratoryAnalyteResult.html) |
| Haemato-Oncology Diagnostic Pathway (Shire to HODS)     | [Haemato-Oncology Diagnostic Pathway](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/HaematoOncologyPathway.md)                   | [ILW - Sub-order Results Delivery LAB-36](ILW.html#sub-orders-lab-35-and-lab-36) | [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
| Pathology to Genomics Reflex                             | [Pathology to Genomics Reflex](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/PathologyToGenomicsReflex.md)             | [ILW - Sub-orders LAB-35/LAB-36](ILW.html#sub-orders-lab-35-and-lab-36)        | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
| Cancer Background Information for Use Cases (Colorectal and Children's Cancer Pathways) | [Cancer Background Information for Use Cases](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/Diagnostics%20Interoperability%20Handbook/11-CancerPathwaysAndStandards.md) | [LTW - LAB-1/LAB-3 Process Flow](LTW.html#lab-1-process-flow)                 | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
| OMICS DSS Result Integration (iGene to DLIMS)           | [OMICS DSS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/reportable-variants.md)                                                | [LTW - Work Order Management (LAB-4)](LTW.html#work-order-management-lab-4) / [Test Results Management (LAB-5)](LTW.html#test-results-management-lab-5) / [ctDNA](ExampleScenario-ctDNA.html) | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Laboratory Information System](StructureDefinition-LaboratoryInformationSystem.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html) / [Variant (Reportable Variant)](StructureDefinition-Variant.html) under [Observations](StructureDefinition-Observation.html) |
| Clarity LIMS Integration (Proposed - Replacing Omics DSS and DLIMS) | [Clarity LIMS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/research/ClarityLIMS.md)                                     | [LTW - Work Order Management (LAB-4)](LTW.html#work-order-management-lab-4) / [Test Results Management (LAB-5)](LTW.html#test-results-management-lab-5) | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html) / [Variant (Reportable Variant)](StructureDefinition-Variant.html) under [Observations](StructureDefinition-Observation.html) |
| NHS England Genomic Order Management Service (GOMS)     | [GOMS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/research/GenomicOrderManagementService.md)                                           | [HIE - Resource Exchange (PCC-44)](HIE.html#resource-exchange-pcc-44) / [ILW - Sub-orders LAB-35/LAB-36](ILW.html#sub-orders-lab-35-and-lab-36) | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Patient](StructureDefinition-Patient.html) |
| Regional Integration Engine (RIE)                       | [Regional Integration Engine (RIE)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/overview.md)                                   | [LTW - LAB-1/LAB-3 Process Flow](LTW.html#lab-1-process-flow)                 | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
| iGene Orders and Reports (Alder Hey, MFT, Liverpool)    | [iGene Orders and Reports](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalOrdersAndReports.md)                            | [LTW - LAB-1/LAB-3 Process Flow](LTW.html#lab-1-process-flow)                 | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
| Whole Genome Sequencing (WGS) Orders (Proposed - Alder Hey, MFT, Liverpool) | [Whole Genome Sequencing (WGS)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/WholeGenomicSequence.md) | [LTW - LAB-1/LAB-3 Process Flow](LTW.html#lab-1-process-flow)                 | [GMS WGS Rare Disease](Questionnaire-GMSWGSRareDisease.html) / [GMS WGS Cancer](Questionnaire-GMSWGSCancerAskAtOrderEntry.html) under [Genomic Test Order](StructureDefinition-GenomicTestOrder.html)     |
| StarLIMS / iGene Integration (Liverpool)                | [StarLIMS](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/starLIMS.md)                                                            | [LTW - LAB-1/LAB-3 Process Flow](LTW.html#lab-1-process-flow) / [Work Order Management (LAB-4)](LTW.html#work-order-management-lab-4) / [ILW - Sub-orders LAB-35/LAB-36](ILW.html#sub-orders-lab-35-and-lab-36) | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Specimen](StructureDefinition-Specimen.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html) |
| Regional Shared Care Records (Greater Manchester Care Record (GMCR)) | [Regional Shared Care Records](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalSharedCareRecords.md)                       | [HIE - Sharing Laboratory Reports (Document)](HIE.html#sharing-laboratory-reports-document-iti-105-and-mdm_t02)                       | [DocumentReference](StructureDefinition-DocumentReference.html)                                                              |
| Regional Shared Care Records (Lancashire and South Cumbria) | [Regional Shared Care Records - Lancashire and South Cumbria (stub)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/RegionalSharedCareRecords.md#lancashire-and-south-cumbria) | [HIE - Sharing Laboratory Reports (Document)](HIE.html#sharing-laboratory-reports-document-iti-105-and-mdm_t02)                       | [DocumentReference](StructureDefinition-DocumentReference.html)                                                              |
| ctDNA NHS England Unified Genomic Record (UGR)          | [ctDNA UGR](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/ctDNAUGR.md)                                                            | [HIE - Sharing Laboratory Reports (Document)](HIE.html#sharing-laboratory-reports-document-iti-105-and-mdm_t02)                       | [Genomic Test Report](StructureDefinition-GenomicTestReport.html) / [Variant (Reportable Variant)](StructureDefinition-Variant.html) under [Observations](StructureDefinition-Observation.html) |
| NE&Y Management Information (ctDNA)                     | [NE&Y Management Information](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/NEYManagementInformation.md)                         | [LTW - Laboratory Order (LAB-1)](LTW.html#laboratory-order-lab-1) / [Filler Order Management (LAB-2)](LTW.html#filler-order-management-lab-2) / [Laboratory Report (LAB-3)](LTW.html#laboratory-report-lab-3) | [Genomic Test Order](StructureDefinition-GenomicTestOrder.html) / [Genomic Test Report](StructureDefinition-GenomicTestReport.html)     |
{:.grid}




### SNOMED CT

UK edition of SNOMED (83821000000107)

### Dependencies

{% include dependency-table.xhtml %}

### Credits

| Role(s)        | Contributor(s)                                             | 
|----------------|------------------------------------------------------------|
|                | North West Genomic Medicine Service Alliance               |
|                | North East and Yorkshire Genomic Medicine Service Alliance |
|                | Alder Hey Children's Hospital Trust                        |
|                | Manchester University NHS Foundation Trust                 |
|                | Liverpool Womens NHS Foundation Trust                      |
|                | The Christie NHS Foundation Trust                          |
|                | NHS England                                                |
| Staff Engineer | Kevin Mayfield, Aire Logic & Mayfield IS                   |  
{:.grid}
