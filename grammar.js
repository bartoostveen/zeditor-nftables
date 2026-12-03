/**
 * @file nftables plugin for the Zed editor
 * @author Bart Oostveen <bart@bartoostveen.nl>
 * @license MIT
 */

/// <reference types="tree-sitter-cli/dsl" />
// @ts-check

export default grammar({
  name: "nftables",

  extras: ($) => [/\s/, /\\\r?\n/, $.comment],

  rules: {
    source_file: ($) => repeat($._item),

    _item: ($) => choice($.block, $._atom),

    block: ($) => seq("{", repeat($._item), "}"),

    _atom: ($) =>
      choice(
        $.string,
        $.variable,
        $.reference,
        $.ip_prefix,
        $.address,
        $.number,
        $.word,
        $.operator,
        $.punctuation,
        "(",
        ")",
        "[",
        "]",
      ),

    comment: (_) => token(seq("#", /[^\n]*/)),

    string: (_) =>
      token(
        choice(
          seq('"', repeat(choice(/[^"\\\n]/, /\\./)), '"'),
          seq("'", repeat(choice(/[^'\\\n]/, /\\./)), "'"),
        ),
      ),

    variable: (_) => token(seq("$", /[A-Za-z_][A-Za-z0-9_.-]*/)),

    reference: (_) => token(seq("@", /[A-Za-z_][A-Za-z0-9_.-]*/)),

    address: (_) =>
      token(
        choice(
          /[0-9]{1,3}(\.[0-9]{1,3}){3}/,
          /[0-9a-fA-F]*(:[0-9a-fA-F]*){2,7}(\.[0-9]{1,3}){0,3}/,
        ),
      ),

    ip_prefix: (_) =>
      token(
        seq(
          choice(
            /[0-9]{1,3}(\.[0-9]{1,3}){3}/,
            /[0-9a-fA-F]*(:[0-9a-fA-F]*){2,7}/,
          ),
          "/",
          /[0-9]{1,3}/,
        ),
      ),

    number: (_) => token(choice(/0[xX][0-9a-fA-F]+/, /[0-9]+/)),

    word: (_) => token(/[A-Za-z_][A-Za-z0-9_.-]*/),

    operator: (_) =>
      token(
        choice(
          "==",
          "!=",
          "<=",
          ">=",
          "<<",
          ">>",
          "<",
          ">",
          "=",
          "!",
          "&",
          "|",
          "^",
          "~",
          "+",
          "-",
          "*",
          "/",
          "%",
          ".",
        ),
      ),

    punctuation: (_) => token(choice(",", ";", ":")),
  },
});
