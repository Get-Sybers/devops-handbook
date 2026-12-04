# -*- coding: utf-8 -*-
# GNU General Public License v3.0+ (see LICENSE or https://www.gnu.org/licenses/gpl-3.0.txt)
"""greet filter: `"ada" | get_sybers.example.greet` -> "hello, ada"."""

from __future__ import absolute_import, annotations, division, print_function

__metaclass__ = type  # pylint: disable=invalid-name

DOCUMENTATION = r"""
name: greet
short_description: Render a greeting
version_added: "0.1.0"
description:
  - Returns C(hello, <name>) for the input string.
options:
  _input:
    description: Name to greet.
    type: str
    required: true
author:
  - get-sybers maintainers
"""

EXAMPLES = r"""
- name: Render a greeting
  ansible.builtin.debug:
    msg: "{{ 'ada' | get_sybers.example.greet }}"
"""

RETURN = r"""
_value:
  description: The greeting.
  type: str
"""

from ansible.errors import AnsibleFilterError


def greet(name):
    if not isinstance(name, str) or not name.strip():
        raise AnsibleFilterError("greet: a non-empty string is required")
    return "hello, %s" % name.strip()


class FilterModule(object):
    """Filter plugin entry point."""

    def filters(self):
        return {"greet": greet}
