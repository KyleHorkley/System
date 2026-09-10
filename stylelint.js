export default {
	extends: "stylelint-config-standard",
	rules: {
		"alpha-value-notation": "percentage",
		"color-named": "never",
		"color-no-hex": true,
		"color-no-invalid-hex": true,
		"comment-empty-line-before": null,
		"comment-whitespace-inside": null,
		"custom-property-empty-line-before": null,
		"declaration-empty-line-before": "never",
		"font-family-name-quotes": "always-unless-keyword",
		"font-weight-notation": "numeric",
		"function-linear-gradient-no-nonstandard-direction": true,
		"function-no-unknown": true,
		"media-feature-range-notation": "prefix",
		"no-descending-specificity": null,
		"no-unknown-animations": true,
		"no-unknown-custom-media": true,
		"property-no-unknown": [true, { checkPrefixed: true }],
		"property-no-vendor-prefix": null,
		"rule-empty-line-before": ["always", { except: ["first-nested"] }],
		"selector-class-pattern": null,
		"selector-id-pattern": null,
		"selector-max-id": 0,
		"selector-no-deprecated": true,
		"selector-no-invalid": true,
		"selector-no-unmatchable": true,
		"selector-not-notation": "simple",
		"unit-no-unknown": true
	},
	overrides: [
		{
			files: ["../Websites/emails/**/*.css"],
			rules: {
				"alpha-value-notation": "number",
				"color-function-alias-notation": null,
				"color-function-notation": null
			}
		}
	]
};
