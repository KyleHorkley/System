import configs from "./stylelint-configs.js";
import stylelint from "stylelint";
import stylistic from "@stylistic/stylelint-plugin";

function getRules() {
	const excludedPrefixes = ["less", "scss", "styled"];
	const overrideRules = Object.groupBy(configs.overrides.flatMap((override) => Object.entries(override.rules)), ([ruleName]) => ruleName);
	const allRules = [...Object.keys(stylelint.rules), ...stylistic.filter(({ ruleName }) => excludedPrefixes.every((prefix) => !ruleName.startsWith(`@stylistic/${prefix}/`))).map(({ ruleName }) => ruleName)];
	const configuredRules = new Set(Iterator.concat(Object.keys(configs.rules), Object.keys(overrideRules), configs.globallyDisabled));
	const errors = {};

	for (const ruleName of allRules) {
		configuredRules.has(ruleName) || (errors[ruleName] ??= new Set()).add("Rule is not configured.");
	}

	for (const ruleName of configuredRules) {
		allRules.includes(ruleName) || (errors[ruleName] ??= new Set()).add("Rule does not exist.");

		const isInRules = Object.hasOwn(configs.rules, ruleName);
		const isInOverrides = Object.hasOwn(overrideRules, ruleName);

		if ((isInRules || isInOverrides) && configs.globallyDisabled.includes(ruleName)) {
			(errors[ruleName] ??= new Set()).add("Rule is configured but globally disabled.");
		}

		if (isInRules && isInOverrides && configs.rules[ruleName] === null && overrideRules[ruleName].every(([, rule]) => rule === null)) {
			(errors[ruleName] ??= new Set()).add("Rule is disabled in main rules and in all overrides that contain it.");
		}

		else if (isInRules && !isInOverrides && configs.rules[ruleName] === null) {
			(errors[ruleName] ??= new Set()).add("Rule is disabled in main rules but doesn't exist in overrides.");
		}

		else if (!isInRules && isInOverrides) {
			(errors[ruleName] ??= new Set()).add("Rule is configured in overrides but not in main rules.");
		}
	}

	const errorsEntries = Object.entries(errors);

	if (errorsEntries.length) {
		throw Object.assign(new Error(` ${errorsEntries.toSorted(([ruleNameA], [ruleNameB]) => ruleNameA.localeCompare(ruleNameB, "en", { sensitivity: "base" })).map(([ruleName, messages], index) => `(${index + 1}/${errorsEntries.length}) ${ruleName}${messages.size === 1 ? "" : ` (${messages.size} errors)`}: [${[...messages].map((message, messageIndex) => `${messages.size === 1 ? "" : `${messageIndex + 1}/${messages.size}: `}${message}`).join("] [")}]`).join(`${" ".repeat(2)}|${" ".repeat(2)}`)} `), { stack: null });
	}

	return configs.rules;
}

export default {
	plugins: ["@stylistic/stylelint-plugin"],
	rules: getRules(),
	overrides: configs.overrides
};
