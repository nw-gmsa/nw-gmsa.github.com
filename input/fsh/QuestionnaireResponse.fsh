Profile:        QuestionnaireResponse
Parent:         http://hl7.org/fhir/StructureDefinition/QuestionnaireResponse
Id:             QuestionnaireResponse
Title:          "QuestionnaireResponse"
Description:    "`Data Capture` DRAFT Initial elaboration"

* subject 1..1 MS
* subject.identifier only NHSIdentifier

* encounter.identifier only HospitalProviderSpellIdentifier

* questionnaire 1..1 MS

Profile:        QuestionnaireResponseGenomicGeneralAskAtOrderEntry
Parent:         QuestionnaireResponse
Id:             QuestionnaireResponseGenomicGeneralAskAtOrderEntry
Title:          "QuestionnaireResponse: Genomic General Ask At Order Entry"
Description:    "The completed [NW Genomic General Ask At Order Questions](Questionnaire-GenomicGeneralAskAtOrderEntry.html), sent with a genomic test order in `ServiceRequest.supportingInfo[questionnaireResponse]`."

* questionnaire = "https://fhir.nwgenomics.nhs.uk/Questionnaire/GenomicGeneralAskAtOrderEntry"
* questionnaire ^short = "The NW Genomic General Ask At Order Questions"
