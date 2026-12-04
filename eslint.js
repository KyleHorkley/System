import js from "./node_modules/eslint/lib/rules/index.js";
import stylistic from "@stylistic/eslint-plugin";
import unicorn from "eslint-plugin-unicorn";
import html from "@html-eslint/eslint-plugin";
import css from "@eslint/css";
import cssicorn from "eslint-cssicorn";
import json from "@eslint/json";
import markdown from "@eslint/markdown";
import configs from "./eslint-configs.js";
import { defineConfig } from "eslint/config";
import htmlScripts from "eslint-plugin-html";

const sources = {
	"": {
		plugin: { rules: Object.fromEntries(js) },
		defaultLanguage: "js"
	},
	"stylistic": {
		plugin: stylistic,
		defaultLanguage: "js"
	},
	"unicorn": {
		plugin: unicorn,
		defaultLanguage: "js"
	},
	"html": {
		plugin: html,
		defaultLanguage: "html"
	},
	"css": {
		plugin: css,
		defaultLanguage: "css"
	},
	"cssicorn": {
		plugin: cssicorn,
		defaultLanguage: "css"
	},
	"json": {
		plugin: json,
		defaultLanguage: "json"
	},
	"markdown": {
		plugin: markdown,
		defaultLanguage: "markdown/gfm"
	}
};

const sourcesEntries = Object.entries(sources);
const mainRuleFullNames = configs.mainRules.map(([ruleFullName]) => ruleFullName);
const errors = Object.create(null);
const appliedMainRuleFullNames = new Set();

function buildRuleset(language) {
	const fullLanguage = language.includes("/") ? language : `${language}/${language}`;
	const rules = {};

	for (const [sourceName, source] of sourcesEntries) {
		for (const [ruleName, rule] of Object.entries(source.plugin.rules)) {
			const ruleFullName = sourceName ? `${sourceName}/${ruleName}` : ruleName;
			const isException = configs.exceptions.includes(ruleFullName);
			const isListedDeprecated = configs.deprecated.includes(ruleFullName);

			if (((isException && (mainRuleFullNames.includes(ruleFullName) || configs.usesDefaultConfig.includes(ruleFullName))) || (!isListedDeprecated && !rule.meta.deprecated)) && (rule.meta.languages?.some((supportedLanguage) => supportedLanguage === "*" || supportedLanguage === fullLanguage || (supportedLanguage.endsWith("/*") && fullLanguage.startsWith(supportedLanguage.slice(0, -1)))) ?? language === source.defaultLanguage)) {
				rules[ruleFullName] = "error";
			}

			else if (!isException && !isListedDeprecated && rule.meta.deprecated) {
				(errors[ruleFullName] ??= new Set()).add("Rule is deprecated but not listed as such.");
			}

			else if (!isException && isListedDeprecated && !rule.meta.deprecated) {
				(errors[ruleFullName] ??= new Set()).add("Rule is wrongfully listed as deprecated.");
			}
		}
	}

	for (const [ruleFullName, rule] of configs.mainRules) {
		if (Object.hasOwn(rules, ruleFullName)) {
			rules[ruleFullName] = rule;
			appliedMainRuleFullNames.add(ruleFullName);
		}
	}

	return rules;
}

function getConfigs() {
	const configsArray = configs.getConfigs(buildRuleset);
	const combinedRuleFullNames = new Set(Iterator.concat(mainRuleFullNames, configsArray.flatMap((config) => Object.keys(config.rules ?? {})), configs.usesDefaultConfig));

	for (const ruleFullName of new Set(Iterator.concat(combinedRuleFullNames, sourcesEntries.flatMap(([sourceName, source]) => Object.keys(source.plugin.rules).map((ruleName) => sourceName ? `${sourceName}/${ruleName}` : ruleName)), configs.exceptions, configs.deprecated))) {
		const [ruleName, sourceName = ""] = ruleFullName.split("/").reverse();
		const source = sources[sourceName];

		if (Object.hasOwn(source?.plugin.rules ?? {}, ruleName)) {
			const isException = configs.exceptions.includes(ruleFullName);
			const isListedDeprecated = configs.deprecated.includes(ruleFullName);
			const isInCombinedRuleFullNames = combinedRuleFullNames.has(ruleFullName);
			const isDeprecated = source.plugin.rules[ruleName].meta.deprecated;

			if (isException) {
				isListedDeprecated && (errors[ruleFullName] ??= new Set()).add("Rule is listed in exceptions but listed as deprecated.");
				isInCombinedRuleFullNames || (errors[ruleFullName] ??= new Set()).add("Rule is listed in exceptions but is not configured.");
				isDeprecated || (errors[ruleFullName] ??= new Set()).add("Rule is listed in exceptions but is not deprecated.");
			}

			else if (isListedDeprecated && isInCombinedRuleFullNames) {
				(errors[ruleFullName] ??= new Set()).add("Rule is configured but listed as deprecated.");
				isDeprecated && errors[ruleFullName].add("Rule is configured but is deprecated.");
			}

			const isInMainRules = mainRuleFullNames.includes(ruleFullName);
			const usesDefaultConfig = configs.usesDefaultConfig.includes(ruleFullName);

			if (!isInMainRules && !usesDefaultConfig && !isException && !isListedDeprecated && !isDeprecated) {
				(errors[ruleFullName] ??= new Set()).add("Rule is not configured in main rules or listed in default configs list.");
			}

			else if (isInMainRules && usesDefaultConfig) {
				(errors[ruleFullName] ??= new Set()).add("Rule is configured in main rules and listed in default configs list.");
			}

			if (isInMainRules && (isException || (!isListedDeprecated && !isDeprecated)) && !appliedMainRuleFullNames.has(ruleFullName)) {
				(errors[ruleFullName] ??= new Set()).add("Rule does not apply to any configured language.");
			}
		}

		else {
			(errors[ruleFullName] ??= new Set()).add("Rule does not exist.");
		}
	}

	const errorsEntries = Object.entries(errors);

	if (errorsEntries.length) {
		throw new Error(`\n${errorsEntries.toSorted(([ruleFullNameA], [ruleFullNameB]) => ruleFullNameA.localeCompare(ruleFullNameB, "en", { sensitivity: "base" })).map(([ruleFullName, messages]) => {
			const messagesArray = [...messages];

			return `\n${" ".repeat(4)}- ${ruleFullName}:${messagesArray.length === 1 ? ` ${messagesArray[0]}` : `\n${messagesArray.map((message) => `${" ".repeat(8)}- ${message}`).join("\n")}`}`;
		}).join("\n")}\n`);
	}

	return configsArray;
}

export default defineConfig([
	{
		files: ["**/*.{js,mjs,cjs,jsx,html,css,json,jsonc,md}"],
		plugins: {
			...Object.fromEntries(sourcesEntries.filter(([sourceName]) => sourceName).map(([sourceName, source]) => [sourceName, source.plugin])),
			htmlScripts
		}
	},
	getConfigs()
]);
