import os

import testinfra.utils.ansible_runner

testinfra_hosts = testinfra.utils.ansible_runner.AnsibleRunner(
    os.environ['MOLECULE_INVENTORY_FILE']).get_hosts('all')


def test_hosts_file(host):
    f = host.file('/etc/hosts')

    assert f.exists
    assert f.user == 'root'
    assert f.group == 'root'


def test_loki_binary_present(host):
    # /opt/loki/loki is a symlink to loki-linux-<arch> — host.file follows it
    f = host.file('/opt/loki/loki')

    assert f.exists
    assert f.user == 'root'


def test_logcli_binary_present(host):
    f = host.file('/opt/loki/logcli')

    assert f.exists


def test_loki_config_present(host):
    f = host.file('/etc/loki/config.yml')

    assert f.exists
    assert f.user == 'root'


def test_loki_http_listening(host):
    socket = host.socket('tcp://127.0.0.1:3100')

    assert socket.is_listening
