# Capability: image-to-numeric-conversion

## Purpose

Convert cleaned glyph skeletons into the ordered lsign sequences consumed by the translator and checker, using one stable entity contract across conversion, review, and corpus normalization.

## Requirements

### Requirement: Skeleton conversion produces lsigns
Feature: The converter SHALL produce ordered lsigns from a skeleton.

Rule: A closed trace is a loop and a straight or curved trace is linear.

The converter SHALL turn a skeleton into a wsign whose lsigns each carry `:ltype`, `:lineseq`, and `:len`. Closed traces SHALL have `:ltype 0`; straight and curved traces SHALL have `:ltype 1`.

#### Scenario: Closed trace becomes a loop lsign
- **GIVEN** a skeleton containing one closed trace
- **WHEN** the skeleton is converted into a wsign
- **THEN** the wsign contains one lsign with `:ltype` 0
- **AND** its `:lineseq` follows the trace in order
- **AND** its `:len` is a positive integer

#### Scenario: Linear trace becomes a linear lsign
- **GIVEN** a skeleton containing one straight trace
- **WHEN** the skeleton is converted into a wsign
- **THEN** the wsign contains one lsign with `:ltype` 1
- **AND** its `:lineseq` follows the trace in order

#### Scenario: Several traces keep their traversal order
- **GIVEN** a skeleton containing several usable traces
- **WHEN** the skeleton is converted into a wsign
- **THEN** each trace yields one lsign
- **AND** the lsigns appear in the order the traces were traversed

### Requirement: Converted lsigns use the established entity keys
Rule: A converter result SHALL be ready for every lsign consumer without translation.

#### Scenario: Non-empty conversion
- **GIVEN** a skeleton that yields at least one lsign
- **WHEN** the skeleton is converted
- **THEN** every lsign has `:ltype`, `:lineseq`, and `:len`
- **AND** no `:start` or `:end` fields are present

### Requirement: Unusable input yields no lsigns
Rule: A glyph with no usable trace SHALL produce an empty wsign.

#### Scenario: Blank skeleton
- **GIVEN** a skeleton with no foreground cells
- **WHEN** the skeleton is converted
- **THEN** the resulting wsign contains no lsigns

#### Scenario: No trace long enough to form a sign
- **GIVEN** a skeleton whose traces are all too short to form a sign
- **WHEN** the skeleton is converted
- **THEN** the resulting wsign contains no lsigns

### Requirement: Corpus normalization preserves the saved-entry contract
Rule: A normalized lsign SHALL be filed without adding conversion-internal fields.

#### Scenario: Saving a reviewed sign
- **GIVEN** a converted lsign whose `:lineseq` is offset from the glyph origin
- **WHEN** the reviewed sign is normalized for the corpus
- **THEN** its `:lineseq` is rebased to the origin
- **AND** its `:len`, `:width`, and `:height` describe the rebased sequence
- **AND** the filed corpus entry uses the established lsign keys

### Requirement: Conversion is uniform across application paths
Feature: Translation, corpus growth, and review SHALL rely on the same lsign contract.

#### Scenario: Same glyph in two paths
- **GIVEN** a glyph image loaded by both the translate action and the checker
- **WHEN** each path converts the glyph
- **THEN** both receive wsigns whose lsigns use `:ltype`, `:lineseq`, and `:len`
- **AND** the checker can show one review row per lsign
