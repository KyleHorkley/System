import { defineConfig } from "eslint/config";
import js from "@eslint/js";
import stylistic from "@stylistic/eslint-plugin";
import unicorn from "eslint-plugin-unicorn";
import html from "@html-eslint/eslint-plugin";
import markdown from "@eslint/markdown";
import htmlScripts from "eslint-plugin-html";
import htmlParser from "@html-eslint/parser";
import css from "@eslint/css";
import json from "@eslint/json";

export default defineConfig([
	/* General */
	{
		files: ["**/*.{js,mjs,cjs,jsx,html,md}"],
		ignores: ["_home/resources/AGENTS.md"],
		plugins: {
			js,
			"@stylistic": stylistic,
			unicorn,
			html,
			markdown,
			htmlScripts
		},
		extends: [
			"js/all",
			"@stylistic/all",
			"unicorn/all",
			"html/all",
			"markdown/processor"
		],
		languageOptions: {
			globals: {
				$: "readonly",
				alert: "readonly",
				Blob: "readonly",
				console: "readonly",
				document: "readonly",
				DOMParser: "readonly",
				URL: "readonly",
				URLSearchParams: "readonly",
				window: "readonly"
			},
			parserOptions: { ecmaFeatures: { jsx: true } }
		},
		rules: {
			/* General - JavaScript */
			"camelcase": ["error", { properties: "never" }],
			"capitalized-comments": "off",
			"complexity": "off",
			"default-case": "off",
			"func-style": ["error", "declaration", { allowArrowFunctions: true }],
			"id-length": "off",
			"max-depth": "off",
			"max-lines-per-function": "off",
			"max-lines": "off",
			"max-params": "off",
			"max-statements": "off",
			"no-implicit-globals": ["error", { lexicalBindings: true }],
			"no-inline-comments": ["error", { ignorePattern: "^(?: html | ?eslint-(?:enable|disable) .+ ?)$" }],
			"no-loop-func": "off",
			"no-magic-numbers": "off",
			"no-plusplus": "off",
			"no-ternary": "off",
			"no-unneeded-ternary": ["error", { defaultAssignment: false }],
			"no-unused-expressions": ["error", { allowShortCircuit: true }],
			"object-shorthand": [
				"error",
				"always",
				{
					avoidExplicitReturnArrows: true,
					avoidQuotes: true
				}
			],
			"one-var": ["error", "never"],
			"prefer-named-capture-group": "off",
			"radix": "off",
			"sort-imports": "off",
			"sort-keys": "off",
			"strict": ["error", "global"],

			/* General - JavaScript (Stylistic) */
			"@stylistic/array-bracket-newline": [
				"error",
				{
					minItems: 4,
					multiline: true
				}
			],
			"@stylistic/array-element-newline": [
				"error",
				{
					minItems: 4,
					multiline: true
				}
			],
			"@stylistic/brace-style": ["error", "stroustrup"],
			"@stylistic/curly-newline": ["error", "always"],
			"@stylistic/function-call-argument-newline": ["error", "never"],
			"@stylistic/function-paren-newline": ["error", "never"],
			"@stylistic/indent": ["error", "tab"],
			"@stylistic/lines-around-comment": "off",
			"@stylistic/multiline-comment-style": "off",
			"@stylistic/multiline-ternary": ["error", "never"],
			"@stylistic/newline-per-chained-call": "off",
			"@stylistic/no-extra-parens": [
				"error",
				"all",
				{
					nestedBinaryExpressions: false,
					returnAssign: false
				}
			],
			"@stylistic/no-mixed-operators": "error",
			"@stylistic/no-mixed-spaces-and-tabs": "error",
			"@stylistic/no-multi-spaces": "error",
			"@stylistic/no-multiple-empty-lines": [
				"error",
				{
					max: 1,
					maxBOF: 0,
					maxEOF: 0
				}
			],
			"@stylistic/object-curly-spacing": ["error", "always", { emptyObjects: "never" }],
			"@stylistic/object-curly-newline": [
				"error",
				{
					ExportDeclaration: "never",
					ImportDeclaration: "never",
					ObjectExpression: {
						minProperties: 2,
						multiline: true
					},
					ObjectPattern: "never",
					TSEnumBody: {
						minProperties: 2,
						multiline: true
					},
					TSInterfaceBody: {
						minProperties: 2,
						multiline: true
					},
					TSTypeLiteral: {
						minProperties: 2,
						multiline: true
					}
				}
			],
			"@stylistic/padded-blocks": ["error", "never"],
			"@stylistic/padding-line-between-statements": [
				"error",
				{
					blankLine: "always",
					prev: "*",
					next: "*"
				},
				{
					blankLine: "never",
					prev: "import",
					next: "import"
				},
				{
					blankLine: "never",
					prev: ["singleline-const", "singleline-let", "singleline-var"],
					next: ["singleline-const", "singleline-let", "singleline-var"]
				},
				{
					blankLine: "never",
					prev: ["break", "continue", "singleline-expression"],
					next: ["break", "continue", "singleline-expression"]
				}
			],
			"@stylistic/quote-props": ["error", "consistent-as-needed"],
			"@stylistic/space-before-function-paren": ["error", { named: "never" }],
			"@stylistic/spaced-comment": ["error", "always", { block: { balanced: true } }],
			"@stylistic/wrap-iife": ["error", "inside", { functionPrototypeMethods: true }],

			/* General - JavaScript (Unicorn) */
			"unicorn/comment-content": ["error", { checkUniformCase: false }],
			"unicorn/consistent-arrow-return-style": "off",
			"unicorn/consistent-compound-words": [
				"error",
				{
					checkDefaultAndNamespaceImports: true,
					checkProperties: true,
					checkShorthandImports: true,
					checkShorthandProperties: true
				}
			],
			"unicorn/explicit-length-check": "off",
			"unicorn/iteration-fallback-style": "off",
			"unicorn/logical-assignment-operators": ["error", "always", { enforceForIfStatements: true }],
			"unicorn/name-replacements": "off",
			"unicorn/no-array-callback-reference": "off",
			"unicorn/no-array-reverse": "off",
			"unicorn/no-break-in-nested-loop": "off",
			"unicorn/no-global-object-property-assignment": "off",
			"unicorn/no-immediate-mutation": ["error", { checkConditionals: true }],
			"unicorn/no-invalid-argument-count": "off",
			"unicorn/no-keyword-prefix": "off",
			"unicorn/no-null": "off",
			"unicorn/no-top-level-assignment-in-function": "off",
			"unicorn/no-unreadable-for-of-expression": "off",
			"unicorn/no-unsafe-dom-html": "off",
			"unicorn/numeric-separators-style": "off",
			"unicorn/prefer-await": "off",
			"unicorn/prefer-combined-guards": ["error", { checkCompoundConditions: true }],
			"unicorn/prefer-continue": "off",
			"unicorn/prefer-dom-node-html-methods": "off",
			"unicorn/prefer-early-return": "off",
			"unicorn/prefer-global-this": "off",
			"unicorn/prefer-minimal-ternary": [
				"error",
				{
					checkComputedMemberAccess: true,
					checkVaryingBase: true
				}
			],
			"unicorn/prefer-number-coercion": "off",
			"unicorn/prefer-observer-apis": "off",
			"unicorn/prefer-query-selector": "off",
			"unicorn/prefer-scoped-selector": "off",
			"unicorn/prefer-set-has": "off",
			"unicorn/prefer-single-call": ["error", { ignore: ["window.dataLayer.push"] }],
			"unicorn/prefer-temporal": "off",
			"unicorn/prefer-top-level-await": "off",
			"unicorn/require-css-escape": "off",
			"unicorn/require-number-to-fixed-digits-argument": "off",
			"unicorn/single-line-block-comment-style": "off",

			/* General - HTML */
			"html/attrs-newline": "off",
			"html/element-newline": "off",
			"html/head-order": [
				"error",
				{
					ignores: [
						{
							tagPattern: "^link$",
							attrKeyPattern: "^rel$",
							attrValuePattern: "^(?:stylesheet|preconnect)$"
						},
						{ tagPattern: "^script$" }
					]
				}
			],
			"html/id-naming-convention": "off",
			"html/indent": ["error", "tab", { ignoreComment: true }],
			"html/max-element-depth": "off",
			"html/no-empty-headings": "off",
			"html/no-extra-spacing-tags": [
				"error",
				{
					disallowInAssignment: true,
					disallowTabs: true
				}
			],
			"html/no-inline-styles": "off",
			"html/no-multiple-empty-lines": ["error", { max: 0 }],
			"html/no-target-blank": "off",
			"html/quotes": ["error", "double", { enforceTemplatedAttrValue: true }],
			"html/require-button-type": "off",
			"html/require-closing-tags": ["error", { selfClosing: "always" }],
			"html/require-content": "off",
			"html/require-explicit-size": "off",
			"html/require-input-label": "off",
			"html/require-open-graph-protocol": [
				"error",
				[
					"og:title",
					"og:site_name",
					"og:url",
					"og:description",
					"og:image",
					"og:type"
				]
			],
			"html/sort-attrs": [
				"error",
				{
					priority: [
						/* General - HTML - Value Attributes */
						"charset",
						"type",
						"name",
						"property",
						"content",
						"rel",
						"href",
						"target",
						{ pattern: "^(?:data-)?src$" },
						"id",
						"viewBox",
						"x",
						"x1",
						"x2",
						"cx",
						"y",
						"y1",
						"y2",
						"cy",
						"r",
						"fill",
						"gradientUnits",
						"offset",
						"stop-color",
						"alt",
						"draggable",
						"minlength",
						"maxlength",
						"autocomplete",
						"autocorrect",
						"inputmode",
						"datetime",
						"class",
						"action",
						"method",
						"placeholder",
						"value",
						"title",
						"width",
						"height",
						"preload",
						"d",
						"points",
						{
							pattern: "^data-.+$",
							order: "alphabetically"
						},
						"style",
						"role",
						"tabindex",
						{
							pattern: "^aria-.+$",
							order: "alphabetically"
						},

						/* General - HTML - Toggle Attributes */
						"async",
						"defer",
						"allowfullscreen",
						"autoplay",
						"disablepictureinpicture",
						"loop",
						"muted",
						"playsinline",
						"required",
						"autofocus",
						"selected",
						"disabled"
					]
				}
			],
			"html/use-baseline": "off"
		}
	},

	/* HTML */
	{
		files: ["**/*.html"],
		languageOptions: { parser: htmlParser },
		rules: {
			/* HTML - JavaScript */
			"func-names": "off",
			"no-param-reassign": "off",
			"no-undef": "off",
			"no-var": "off",
			"strict": "off",

			/* HTML - JavaScript (Stylistic) */
			"@stylistic/eol-last": "off",
			"@stylistic/spaced-comment": "off",

			/* HTML - JavaScript (Unicorn) */
			"unicorn/prefer-add-event-listener": "off",

			/* HTML - HTML */
			"html/no-extra-spacing-tags": [
				"error",
				{
					disallowInAssignment: true,
					disallowMissing: true,
					disallowTabs: true
				}
			],
			"html/no-multiple-empty-lines": ["error", { max: 1 }]
		}
	},

	/* CSS */
	{
		files: ["**/*.css"],
		plugins: { css },
		extends: ["css/recommended"],
		language: "css/css",
		rules: {
			"css/no-important": "off",
			"css/no-invalid-properties": "off",
			"css/selector-complexity": ["error", { maxIds: 0 }],
			"css/use-baseline": [
				"error",
				{
					allowProperties: [
						"backdrop-filter",
						"resize",
						"text-wrap",
						"text-wrap-style",
						"user-select"
					],
					allowPropertyValues: { "background-clip": ["text"] }
				}
			]
		}
	},

	/* JSON */
	{
		files: ["**/*.json"],
		plugins: { json },
		extends: ["json/recommended"],
		language: "json/json"
	},

	/* JSONC */
	{
		files: ["**/*.jsonc"],
		plugins: { json },
		extends: ["json/recommended"],
		language: "json/jsonc"
	},

	/* Template (JavaScript) */
	{
		files: ["_template/**/*.js"],
		rules: {
			/* Template (JavaScript) - JavaScript */
			"no-unused-vars": "off",

			/* Template (JavaScript) - JavaScript (Unicorn) */
			"unicorn/consistent-function-scoping": "off"
		}
	},

	/* Template (HTML) */
	{
		files: ["_template/**/*.html"],
		rules: { "no-inline-comments": ["error", { ignorePattern: "^[()]$" }] }
	},

	/* Emails (JavaScript) */
	{
		files: ["emails/**/*.js"],
		rules: {
			/* Emails (JavaScript) - JavaScript */
			"no-alert": "off",
			"no-unused-vars": "off",

			/* Emails (JavaScript) - JavaScript (Unicorn) */
			"unicorn/template-indent": "off",

			/* Emails (JavaScript) - HTML */
			"html/indent": "off",
			"html/no-multiple-empty-lines": ["error", { max: 1 }],
			"html/no-obsolete-attrs": "off",
			"html/no-script-style-type": "off",
			"html/require-closing-tags": "off"
		}
	},

	/* Emails (HTML) */
	{
		files: ["emails/**/*.html"],
		rules: {
			"html/require-meta-description": "off",
			"html/require-open-graph-protocol": "off"
		}
	},

	/* Testing */
	{
		files: ["_home/resources/testing.js"],
		rules: {
			/* Testing - JavaScript */
			"no-alert": "off",

			/* Testing - JavaScript (Stylistic) */
			"@stylistic/no-multiple-empty-lines": [
				"error",
				{
					max: 1,
					maxBOF: 1,
					maxEOF: 0
				}
			]
		}
	},

	/* Agents */
	{
		files: ["_home/resources/AGENTS.md"],
		plugins: { markdown },
		extends: ["markdown/recommended"]
	}
]);
