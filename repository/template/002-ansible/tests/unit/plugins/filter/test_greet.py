# GNU General Public License v3.0+ (see LICENSE or https://www.gnu.org/licenses/gpl-3.0.txt)
from __future__ import absolute_import, annotations, division, print_function

__metaclass__ = type  # pylint: disable=invalid-name

import pytest
from ansible.errors import AnsibleFilterError

from ansible_collections.get_sybers.example.plugins.filter.greet import greet


@pytest.mark.parametrize(
    ("name", "expected"),
    [
        ("ada", "hello, ada"),
        ("  ada  ", "hello, ada"),
    ],
)
def test_greet(name, expected):
    assert greet(name) == expected


def test_greet_rejects_empty():
    with pytest.raises(AnsibleFilterError):
        greet("   ")
