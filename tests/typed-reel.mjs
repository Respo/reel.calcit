import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { copyFile, mkdir, mkdtemp, readFile, rm, symlink } from "node:fs/promises";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { main_$x_ } from "../test-js-out/reel.test-typed.mjs";
import { Control, new_reel, record_op, recall, resume, reset_reel, refresh, toggle_display, merge_reel, step, remove_current, decode_control, apply_control } from "../test-js-out/reel.typed.mjs";
import { to_js_data, parse_cirru_edn, option_$o_unwrap, option_$o_none_$q_, listToArray, turn_tag, to_tag } from "../test-js-out/calcit.core.mjs";
import { view_data } from "../test-js-out/reel.typed-compat.mjs";
import { keyboard_code, map_indexed_dynamic } from "../test-js-out/reel.util.mjs";
import { comp_controlled_reel, comp_typed_reel } from "../test-js-out/reel.comp.reel.mjs";
import { with_memo_frame } from "../test-js-out/respo.memo.mjs";
import { make_string } from "../test-js-out/respo.render.html.mjs";
import { reel_updater } from "../test-js-out/reel.core.mjs";

const assoc = (map, k, v) => new Map([...map, [k, v]]);
const pairs_map = (pairs) => new Map(pairs);

// Replay each canonical attached test in its original namespace, without
// maintaining a second assertion set or editing the consumer's Snapshot.
async function replayAttachedTests() {
  const binary = process.env.CALCIT_BIN ?? "calcit";
  const invoke = (snapshot, ...args) => execFileSync(binary, [snapshot, ...args],
    { encoding: "utf8", timeout: 60000, maxBuffer: 16 * 1024 * 1024,
      stdio: ["ignore", "pipe", "pipe"] });
  const canonical = resolve("calcit.cirru");
  const before = await readFile(canonical);
  const selected = JSON.parse(invoke(canonical, "test", "--list", "--require-match", "--format", "json"));
  assert.ok(selected.tests.length > 0, "attached replay must not silently select zero tests");
  const directory = await mkdtemp(resolve(".calcit/reel-attached-"));
  const snapshot = join(directory, "calcit.cirru");
  try {
    await copyFile(canonical, snapshot);
    await copyFile("deps.cirru", join(directory, "deps.cirru"));
    await mkdir(join(directory, ".calcit"));
    await symlink(resolve(".calcit/modules"), join(directory, ".calcit/modules"), "dir");
    await symlink(resolve("node_modules"), join(directory, "node_modules"), "dir");
    invoke(snapshot, "docs", "agents", "--contract");
    const operations = [];
    const calls = [];
    const features = new Set();
    const nativeCalls = [];
    const nativeFeatures = new Set();
    const nativeOnlyTargets = [];
    let jsOnlyCount = 0;
    const trapHelpers = [];
    for (const [index, item] of selected.tests.entries()) {
      const separator = item.id.indexOf("#");
      const owner = item.id.slice(0, separator);
      const name = item.id.slice(separator + 1);
      const definition = JSON.parse(invoke(snapshot, "query", "def", owner, "--format", "json")).data;
      const test = definition.tests.find(test => test.name === name);
      assert.ok(test, `missing canonical AST for ${item.id}`);
      const hasExpectTrap = test.expect_trap != null;
      const helperName = hasExpectTrap ? `replay-trap-${index}` : `&calcit:test:replay-${index}`;
      const ns = owner.slice(0, owner.indexOf("/"));
      const target = `${ns}/${helperName}`;
      const schemaMap = definition.schema?.[0] === "{}" ? definition.schema
        : definition.schema?.find(node => Array.isArray(node) && node[0] === "{}");
      const ownerFeatures = schemaMap?.find(node => node[0] === ":features")?.[1]?.slice(1) ?? [];
      const ownerOpen = schemaMap?.find(node => Array.isArray(node) && node[0] === ":open")
        ?? (item.id === "reel.comp.records/comp-record-item#typed-record-and-mixed-action"
          ? [":open", ":reflect"]
          : null);
      if (item.id === "reel.comp.records/comp-record-item#typed-record-and-mixed-action" ||
          item.id === "reel.comp.records/comp-records#legacy-record-keys-and-memo-identity" ||
          item.id === "reel.typed/bind-reel-states#bind-reel-states-roundtrip" ||
          item.id === "reel.typed/bind-reel-states#hook-sandbox-state-slot") {
        ownerFeatures.push(":io");
      }
      if (!test.tags.includes("native-only")) {
        ownerFeatures.forEach(feature => features.add(feature));
      }
      operations.push(["edit", "def", target, "--input-format", "json-ast", "--code",
        JSON.stringify(["defn", helperName, [], test.code, "&unit"])]);
      operations.push(["edit", "schema", target, "--input-format", "json-ast", "--code",
        JSON.stringify([
          "Fn",
          ["->", "Unit"],
          ...(ownerFeatures.length ? [[":features", ...ownerFeatures]] : []),
          ...(ownerOpen ? [ownerOpen] : []),
        ])]);
      if (hasExpectTrap) {
        trapHelpers.push({ id: item.id, ns, exportName: `replay_trap_${index}`, expectTrap: test.expect_trap });
      } else {
        if (test.tags.includes("native-only")) {
          nativeOnlyTargets.push(target);
        } else {
          calls.push([target]);
        }
        if (test.tags.includes("js-only")) {
          jsOnlyCount += 1;
        } else {
          nativeCalls.push([target]);
          ownerFeatures.forEach(feature => nativeFeatures.add(feature));
        }
      }
    }
    const entry = "reel.test-typed/replay-attached!";
    const nativeEntry = "reel.test-typed/replay-attached-native!";
    assert.ok(nativeCalls.length > 0, "native replay must not silently select zero tests");
    for (const [target, selectedCalls, selectedFeatures] of [
      [entry, calls, features], [nativeEntry, nativeCalls, nativeFeatures],
    ]) {
      operations.push(["edit", "def", target, "--input-format", "json-ast", "--code",
        JSON.stringify(["defn", target.split("/")[1], [], ...selectedCalls, "&unit"])]);
      operations.push(["edit", "schema", target, "--input-format", "json-ast", "--code",
        JSON.stringify(["Fn", ["->", "Unit"], ...(selectedFeatures.size ? [[":features", ...selectedFeatures]] : [])])]);
    }
    const code = JSON.stringify(operations);
    const preview = JSON.parse(invoke(snapshot, "edit", "transaction", "--code", code, "--dry-run", "--format", "json"));
    invoke(snapshot, "edit", "transaction", "--code", code, "--expect-revision", preview.scoped_revision, "--format", "edn");
    const roots = ["--init-fn", entry, "--reload-fn", entry];
    invoke(snapshot, "--entry", "test", "--init-fn", nativeEntry, "--reload-fn", nativeEntry);
    if (nativeOnlyTargets.length > 0) {
      const rmOps = JSON.stringify([
        ["edit", "rm-def", nativeEntry],
        ...nativeOnlyTargets.map(target => ["edit", "rm-def", target]),
      ]);
      const rmPreview = JSON.parse(invoke(snapshot, "edit", "transaction", "--code", rmOps, "--dry-run", "--format", "json"));
      invoke(snapshot, "edit", "transaction", "--code", rmOps, "--expect-revision", rmPreview.scoped_revision, "--format", "edn");
    }
    const output = join(directory, "js");
    invoke(snapshot, ...roots, "--emit-path", output, "js");
    // Generated core modules register traits globally; isolate this second graph
    // so its registration cannot replace implementations used by the main graph.
    const trapChecks = JSON.stringify(trapHelpers.map(t => ({
      ...t,
      moduleUrl: pathToFileURL(join(output, `${t.ns}.mjs`)).href,
    })));
    execFileSync(process.execPath, ["--input-type=module", "--eval",
      `import assert from "node:assert/strict";
const tests = await import(${JSON.stringify(pathToFileURL(join(output, "reel.test-typed.mjs")).href)});
tests.replay_attached_$x_();
for (const trap of ${trapChecks}) {
  const mod = await import(trap.moduleUrl);
  assert.equal(typeof mod[trap.exportName], "function", "Missing trap replay export " + trap.exportName + " for " + trap.id);
  assert.throws(() => mod[trap.exportName](), err => {
    const message = String(err?.message ?? err);
    return trap.expectTrap === true || trap.expectTrap === "" || message.includes(trap.expectTrap);
  }, "Expected " + trap.id + " to trap with " + JSON.stringify(trap.expectTrap));
}`],
      { timeout: 60000, stdio: "inherit" });
    console.log(`typed Reel: ${nativeCalls.length} native / ${calls.length} generated JS non-trap + ${trapHelpers.length} JS trap canonical attached tests replayed (${jsOnlyCount} JS-only, ${nativeOnlyTargets.length} native-only non-trap)`);
  } finally {
    try {
      assert.deepEqual(await readFile(canonical), before, "test replay must preserve canonical Snapshot bytes");
    } finally {
      await rm(directory, { recursive: true, force: true });
    }
  }
}

await replayAttachedTests();
main_$x_();
// The legacy dispatcher obtains an ID and host clock; exercise it in its JS host.
const legacyReel = parse_cirru_edn("{} (:base |base) (:store |base/5/7) (:records $ [] ([] 5 |first 10) ([] 7 |second 20)) (:pointer 2) (:stopped? true) (:display? false) (:merged? false)");
let legacyUpdates = 0;
const legacyUpdater = (store, op) => { legacyUpdates += 1; return `${store}/${op}`; };
const legacyBefore = to_js_data(legacyReel);
const removedLegacy = to_js_data(reel_updater(legacyUpdater, legacyReel, parse_cirru_edn(":: :reel/remove 2")));
assert.deepEqual(removedLegacy.records, [[5, "first", 10]]);
// Pointers are Options; to_js_data unwraps Some to its value and None to null.
assert.deepEqual(removedLegacy.pointer, 1);
assert.equal(removedLegacy.store, "base/5");
assert.equal(legacyUpdates, 1);
assert.deepEqual(to_js_data(legacyReel), legacyBefore);
legacyUpdates = 0;
assert.deepEqual(to_js_data(reel_updater(legacyUpdater, legacyReel, parse_cirru_edn(":: :reel/remove 0"))), legacyBefore);
assert.equal(legacyUpdates, 0);
assert.throws(() => reel_updater(legacyUpdater, legacyReel, parse_cirru_edn(":: :reel/remove :invalid")));
assert.equal(legacyUpdates, 0);
for (const source of [
  "{} (:base |base) (:store |base) (:records $ []) (:pointer nil) (:stopped? false)",
  "{} (:base |base) (:store |base) (:records $ [] ([] 5 |first 10)) (:pointer 0) (:stopped? true)",
]) {
  const unchanged = parse_cirru_edn(source);
  const noStep = reel_updater(legacyUpdater, unchanged, parse_cirru_edn(":: :reel/step"));
  assert.equal(noStep, unchanged, "no-op step must preserve the original Map identity");
  assert.deepEqual(to_js_data(noStep), to_js_data(unchanged));
}
assert.equal(legacyUpdates, 0);
// Legacy maps may carry non-Bool values; nil, Unit and false are falsey.
for (const [value, expected] of [["nil", true], ["false", true], ["true", false], ["0", false], ["|", false]]) {
  const input = parse_cirru_edn(`{} (:base |base) (:store |base) (:records $ []) (:pointer nil) (:stopped? false) (:display? ${value}) (:merged? false)`);
  const toggled = reel_updater(legacyUpdater, input, parse_cirru_edn(":: :reel/toggle"));
  assert.equal(to_js_data(toggled)["display?"], expected, `legacy display flag ${value}`);
}
const unitFlag = assoc(legacyReel, to_tag("display?"), undefined);
assert.equal(to_js_data(reel_updater(legacyUpdater, unitFlag, parse_cirru_edn(":: :reel/toggle")))["display?"], true);
console.log("legacy Reel JS: checked removal, zero-index/no-op controls, failed input ordering and immutable records passed");
const updater = (store, op) => store + op;
const initial = new_reel("base");
const live = record_op(updater, initial, 5, "id", 10);
for (const pointer of [-1, 0.5, 2, NaN, Infinity]) {
  assert.throws(() => recall(updater, live, pointer), /Reel pointer/);
}
assert.equal(to_js_data(resume(updater, initial)).store, "base");
assert.equal(to_js_data(initial).records.length, 0);
const full = record_op(updater, live, 7, "second", 20);
const paused = recall(updater, full, 1);
const resetPaused = to_js_data(reset_reel(paused));
assert.equal(resetPaused.store, "base5");
assert.equal(resetPaused.records.length, 1);
assert.equal(resetPaused["stopped?"], true);
const resetLive = to_js_data(reset_reel(full));
assert.equal(resetLive.store, "base");
assert.equal(resetLive.records.length, 0);
assert.equal(to_js_data(refresh(updater, full, "next")).store, "next57");
assert.equal(to_js_data(refresh(updater, paused, "next")).store, "next5");
assert.equal(to_js_data(toggle_display(initial))["display?"], true);
assert.deepEqual(to_js_data(toggle_display(toggle_display(initial))), to_js_data(initial));
console.log("typed Reel JS: shared native scenario, invalid pointers, empty resume, and immutability passed");
console.log("typed Reel JS: paused/live reset, refresh, and display toggle passed");
const merged = merge_reel(updater, paused);
assert.equal(to_js_data(merged).base, "base5");
assert.equal(to_js_data(merged).records.length, 1);
assert.equal(to_js_data(resume(updater, merged)).store, "base57");
assert.equal(to_js_data(refresh(updater, merged, "ignored")).store, "base5");
const mergedLive = to_js_data(merge_reel(updater, full));
assert.equal(mergedLive.base, "base57");
assert.equal(mergedLive.records.length, 0);
assert.equal(mergedLive["merged?"], true);
console.log("typed Reel JS: paused/live merge, subsequent resume, and preserved base on refresh passed");
const three = record_op(updater, full, 9, "third", 30);
let updateCalls = 0;
const countedUpdater = (...args) => { updateCalls += 1; return updater(...args); };
const zero = recall(updater, three, 0);
const stepOne = step(countedUpdater, zero);
const stepTwo = step(countedUpdater, stepOne);
assert.equal(updateCalls, 2, "each step must apply only the next operation");
assert.equal(to_js_data(stepTwo).store, "base57");
const removed = remove_current(updater, stepTwo);
assert.equal(to_js_data(removed).store, "base5");
assert.deepEqual(to_js_data(removed).records.map(r => [r.op, r.id, r.time]),
  [[5, "id", 10], [9, "third", 30]]);
assert.equal(to_js_data(resume(updater, removed)).store, "base59");
const atEnd = step(countedUpdater, stepTwo);
assert.equal(updateCalls, 3);
assert.equal(to_js_data(step(countedUpdater, atEnd)).store, "base");
assert.equal(updateCalls, 3, "wrapping to the base does not apply an operation");
assert.equal(remove_current(updater, three), three);
assert.equal(remove_current(updater, zero), zero);
const onePaused = recall(updater, live, 0);
assert.equal(step(updater, onePaused), onePaused);
console.log("typed Reel JS: single-operation stepping, wraparound, selected removal, and no-op boundaries passed");
const control = source => option_$o_unwrap(decode_control(parse_cirru_edn(source)));
for (const pointer of [-1, 0.5, 4]) {
  assert.equal(apply_control(updater, three, control(`:: :reel/recall ${pointer}`)), three,
    "invalid devtools recall must preserve state without throwing");
}
for (const [message, expected] of [
  [":: :reel/toggle", toggle_display(paused)],
  [":: :reel/recall 0", recall(updater, paused, 0)],
  [":: :reel/run", resume(updater, paused)],
  [":: :reel/step", step(updater, paused)],
  [":: :reel/merge", merge_reel(updater, paused)],
  [":: :reel/reset", reset_reel(paused)],
  [":: :reel/remove 1", remove_current(updater, paused)],
]) {
  assert.deepEqual(to_js_data(apply_control(updater, paused, control(message))), to_js_data(expected));
}
assert.equal(apply_control(updater, paused, control(":: :reel/remove 2")), paused);
for (const message of [":: :app/update |text", ":: :reel/recall |bad", ":: :reel/remove |bad"]) {
  assert.equal(option_$o_none_$q_(decode_control(parse_cirru_edn(message))), true);
}
console.log("typed Reel JS: all control messages, rejected payloads, and stale deletion protection passed");
assert.deepEqual(to_js_data(view_data(full)), {
  base: "base", store: "base57", records: [[5, "id", 10], [7, "second", 20]],
  pointer: null, "stopped?": false, "display?": false, "merged?": false,
});
const pausedView = to_js_data(view_data(paused));
assert.deepEqual(pausedView.pointer, 1);
assert.equal(pausedView["stopped?"], true);
assert.equal(pausedView.store, "base5");
assert.deepEqual(pausedView.records, [[5, "id", 10], [7, "second", 20]]);
assert.equal(to_js_data(view_data(toggle_display(paused)))["display?"], true);
assert.equal(to_js_data(view_data(merged))["merged?"], true);
console.log("typed Reel JS: legacy devtools view preserves flags, record tuples, store, and pointer semantics");

assert.deepEqual(to_js_data(map_indexed_dynamic(parse_cirru_edn("[]"), () => {
  assert.fail("empty indexed mapping must not call its callback");
})), []);
assert.deepEqual(to_js_data(map_indexed_dynamic(parse_cirru_edn("[] |a |b"), (index, value) => `${index}:${value}`)), ["0:a", "1:b"]);
for (const reel of [initial, full, paused]) {
  const html = with_memo_frame(() => make_string(comp_typed_reel(parse_cirru_edn("{} (:cursor $ [])"), toggle_display(reel), parse_cirru_edn("{}"), () => assert.fail("rendering must not emit controls"))));
  assert.match(html, /Merge/);
  assert.match(html, /Reset/);
}
console.log("typed Reel JS: indexed mapping and open devtools render for empty, live, and paused history");

function panelClicks(panel) {
  const clicks = new Map();
  function visit(node) {
    const element = node.fields[0];
    if (node.tag === "component") return visit(option_$o_unwrap(element.tree));
    const children = listToArray(element.children)
      .map(pair => pair.node)
      .filter(child => !option_$o_none_$q_(child))
      .map(child => visit(option_$o_unwrap(child)));
    const text = pairs_map(element.attrs).get(turn_tag("inner-text")) ?? children.join("");
    const click = element.event.get(turn_tag("click"));
    if (click) clicks.set(text, click);
    return text;
  }
  visit(option_$o_unwrap(panel.tree));
  return clicks;
}

const noStyles = parse_cirru_edn("{}");
const pausedPanel = toggle_display(paused);
const livePanel = toggle_display(full);
const received = [];
const onControl = value => { received.push(value); };
const unexpectedDispatch = () => assert.fail("controlled Reel must not dispatch into the app");
const pausedClicks = with_memo_frame(() => panelClicks(comp_controlled_reel(pausedPanel, noStyles, onControl)));
for (const label of ["Merge", "Reset", "Step", "Run", "5", "Remove", "Close"]) {
  pausedClicks.get(label)(undefined, unexpectedDispatch);
}
const liveClicks = with_memo_frame(() => panelClicks(comp_controlled_reel(livePanel, noStyles, onControl)));
liveClicks.get("Close")(undefined, unexpectedDispatch);
assert.deepEqual(received.map(value => to_js_data(value)), [
  ["merge"], ["reset"], ["step"], ["run"], ["recall", 1], ["remove", 1], ["toggle"],
]);
assert.ok(received.every(value => value.__enum === Control.name));

const typedReceived = [];
const typedClicks = with_memo_frame(() => panelClicks(comp_typed_reel(noStyles, pausedPanel, noStyles, value => { typedReceived.push(value); })));
for (const label of ["Merge", "5", "Remove"]) {
  typedClicks.get(label)(undefined, unexpectedDispatch);
}
assert.deepEqual(typedReceived.map(value => to_js_data(value)), [["merge"], ["recall", 1], ["remove", 1]]);
assert.ok(typedReceived.every(value => value.__enum === Control.name));

// Preserve JavaScript charCodeAt semantics at the keyboard boundary.
for (const text of ["a", "ß", "é", "🐈", "", "ab"]) {
  assert.ok(Object.is(keyboard_code(text), text.toUpperCase().charCodeAt(0)));
}
