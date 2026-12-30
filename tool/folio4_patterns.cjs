// Independent ECMAScript pattern checks. This is not the Flutter test suite.
const fs = require('node:fs');
const assert = require('node:assert/strict');
const read = p => fs.readFileSync(p,'utf8');
const rules = read('lib/features/v4/alert_rules.dart');
const original = read('lib/features/sms/parser/sms_parser.dart');
const tests = read('test/folio4_test.dart');
const dictionary = {};
for(const [,key,source] of rules.matchAll(/static final (\w+) = rx\(\s*r'([^']+)'/g)){
  dictionary[key] = new RegExp(source,'i');
}
const {receipt,invalidReceipt,_currency,explicitTotal,_request,_date,_card,_intent,sensitive,_scheduled}=dictionary;
const examples = tests.slice(tests.indexOf('for (final body in ['),tests.indexOf('test(\'bill with explicit')).matchAll(/'([^'\n]+)'/g);
let checks=0;
function eq(a,b,why){assert.equal(a,b,why);checks++}
for(const [,msg] of examples){
  eq(_card.test(msg),true,msg);
  eq(_intent.test(msg)||explicitTotal.test(msg),true,msg);
  const m=explicitTotal.exec(msg)||_request.exec(msg);
  eq(Number(m?.[1]?.replaceAll(',','')),12400,msg);
  eq(!!_date.exec(msg),true,msg);
  eq(receipt.test(msg)&&!invalidReceipt.test(msg),false,msg);
}
for(const f of ['not','not yet','never','will be','not been','failed','reversed','pending','if']){
  const msg='Payment of Rs 12,400 '+f+' received towards Credit Card XX0001';
  eq(invalidReceipt.test(msg),true,msg);
}
const positive='Payment of Rs 6000 received towards Credit Card XX0001';
eq(receipt.test(positive)&&!invalidReceipt.test(positive)&&_currency.test(positive),true);
for(const msg of ['OTP','security code','PIN','verification code','passcode'])eq(sensitive.test(msg),true,msg);
eq(_scheduled.test('Upcoming EMI Rs 3941 will be debited on 5 Jan 2027.'),true);
eq(_date.exec('Upcoming EMI Rs 3941 will be debited on 5 Jan 2027.')[1],'5 Jan 2027');
eq(explicitTotal.test('Min due Rs 620. Avl limit Rs 50000.'),false);
eq(_request.test('Min due Rs 620. Avl limit Rs 50000.'),false);
eq(original.includes('AlertRules.affirmative(trimmed)'),true);
eq(original.includes('AlertRules.total(trimmed)'),true);
console.log(checks+' pattern and wiring assertions passed');
