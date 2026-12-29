# Contributing to Folio

Read [AGENTS.md](AGENTS.md) and [PRIVACY.md](PRIVACY.md). Start from the latest candidate branch for Standard changes. Check your diff for generated files, local paths, credentials and unrelated formatting. Use the setup and test commands in [README](README.md).

## Adding SMS formats

1. Invent an example from scratch. Do not use a real SMS, redacted screenshot, financial identifier or email. Start with a failing test in test/standard_contracts_test.dart.
2. Keep sender aliases in BankSmsParser. Reject personal messages, secrets, promotional offers and uncertain payment status before financial extraction. Never infer a credit card tail from a bank account. Test a conflicting issuer, two accounts and a missing tail.
3. Normalise multipart whitespace in the local page adapter. Produce a structured SmsParsedUpdate. Keep bodies, account identifiers beyond the last four and free-form snippets out of durable fields and logs. Fingerprint references before persistence. Verify replay, excluded items and a paused scan.
4. Assert date, exact paise, event type, source, direction and action. A reminder or initiated payment must leave balances unchanged. Confirm a negative example at every new matching boundary. Review ambiguous events instead of weakening cutoffs.
5. Keep parser and reconciliation changes independent of platform I/O. Never add cloud classification or new destinations. Document only formats covered by synthetic tests.

The fixture matrix covers sender recognition for SBI, IPPB, HDFC, ICICI, Axis, Kotak, IDFC FIRST, Bank of Baroda, PNB, Canara, Union, Federal, Amex and IndusInd. A shared invented message exercises parsing and aliases. It cannot establish support for all messages from these institutions or identify a genuine sender.

## UI and security

Use local fonts, tokens, tabular figures and FolioToast. Test small widths, light and dark themes, larger text, disabled motion, keyboard navigation and dock clearance. Use only synthetic in-memory vaults for renders. Keep security tests enabled. Treat release credentials as unavailable to pull requests.
