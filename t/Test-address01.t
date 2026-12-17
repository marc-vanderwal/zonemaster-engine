use strict;
use warnings;

use File::Basename qw( dirname );
use File::Spec::Functions qw( rel2abs );
use lib dirname( rel2abs( $0 ) );
use TestUtil::DSL;

###########
# address01 - https://doc.zonemaster.net/latest/specifications/test-zones/Address-TP/address01.html
testing_test_case 'Address', 'address01';

all_tags qw(A01_ADDR_NOT_GLOBALLY_REACHABLE
  A01_DOCUMENTATION_ADDR
  A01_GLOBALLY_REACHABLE_ADDR
  A01_LOCAL_USE_ADDR
  A01_NO_GLOBALLY_REACHABLE_ADDR
  A01_NO_NAME_SERVERS_FOUND);

root_hints 'ns1' => [ '127.1.0.1', 'fda1:b2:c3::127:1:0:1' ],
           'ns2' => [ '127.1.0.2', 'fda1:b2:c3::127:1:0:2' ];

zone_name_template '{SCENARIO}.{TESTCASE}.xa';

scenario 'GOOD-1' => sub {
    # FIXME: According to RFC 10001, Section 4.1, IPv4-embedded addresses are
    # not acceptable as IPv6 addresses for authoritative nameservers. This
    # means that 64:ff9b::/96 must not be deemed acceptable. Here we do accept
    # ns2.good-1.address01.xa with 64:ff9b::1 - not good!
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.good-1.address01.xa/192.36.148.17;'
                 . 'ns1.good-1.address01.xa/2001:7fe::53;'
                 . 'ns2.good-1.address01.xa/192.175.48.1;'
                 . 'ns2.good-1.address01.xa/64:ff9b::1'
    };
    forbid_others;
};

scenario 'ALL-NON-REACHABLE' => sub {
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => {
        ns_list => 'ns1.all-non-reachable.address01.xa/2001:2::127:11:1:31;'
                 . 'ns3.all-non-reachable.address01.xa/192.0.0.33'
    };
    expect 'A01_LOCAL_USE_ADDR' => {
        ns_list => 'ns1.all-non-reachable.address01.xa/10.0.0.31;'
                 . 'ns2.all-non-reachable.address01.xa/fc00::127:11:1:32'
    };
    expect 'A01_DOCUMENTATION_ADDR' => {
        ns_list => 'ns2.all-non-reachable.address01.xa/203.0.113.32;'
                 . 'ns3.all-non-reachable.address01.xa/3fff::127:11:1:33'
    };
    expect 'A01_NO_GLOBALLY_REACHABLE_ADDR' => {};

    forbid_others;
};

scenario 'MIXED-LOCAL-DOC-1' => sub {
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns1.mixed-local-doc-1.address01.xa/192.168.11.31' };
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns2.mixed-local-doc-1.address01.xa/2001:db8::127:11:1:32' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-local-doc-1.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-local-doc-1.address01.xa/192.36.148.17'
    };

    forbid_others;
};

scenario 'MIXED-LOCAL-DOC-2' => sub {
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns2.mixed-local-doc-2.address01.xa/fc00::127:11:1:32' };
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns1.mixed-local-doc-2.address01.xa/192.0.2.31' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-local-doc-2.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-local-doc-2.address01.xa/192.58.128.30'
    };

    forbid_others;
};

scenario 'MIXED-LOCAL-OTHER-1' => sub {
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns1.mixed-local-other-1.address01.xa/169.254.0.31' };
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => {
        ns_list => 'ns2.mixed-local-other-1.address01.xa/2001:2::127:11:1:32'
    };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-local-other-1.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-local-other-1.address01.xa/192.58.128.30'
    };

    forbid_others;
};

scenario 'MIXED-LOCAL-OTHER-2' => sub {
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns2.mixed-local-other-2.address01.xa/fc00::127:11:1:32' };
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => { ns_list => 'ns1.mixed-local-other-2.address01.xa/198.18.0.31' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-local-other-2.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-local-other-2.address01.xa/192.58.128.30'
    };

    forbid_others;
};

scenario 'MIXED-DOC-OTHER-1' => sub {
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns1.mixed-doc-other-1.address01.xa/198.51.100.31' };
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => { ns_list => 'ns2.mixed-doc-other-1.address01.xa/64:ff9b:1:0:127:11:1:32' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-doc-other-1.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-doc-other-1.address01.xa/192.58.128.30'
    };

    forbid_others;
};

scenario 'MIXED-DOC-OTHER-2' => sub {
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns2.mixed-doc-other-2.address01.xa/3fff::127:11:1:32' };
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => { ns_list => 'ns1.mixed-doc-other-2.address01.xa/240.0.0.31' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => {
        ns_list => 'ns1.mixed-doc-other-2.address01.xa/2001:7fe::53;'
                 . 'ns2.mixed-doc-other-2.address01.xa/192.58.128.30'
    };

    forbid_others;
};

scenario 'MIXED-ALL-1' => sub {
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => { ns_list => 'ns2.mixed-all-1.address01.xa/2002::127:11:1:32' };
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns2.mixed-all-1.address01.xa/203.0.113.32' };
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns1.mixed-all-1.address01.xa/172.16.0.31' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => { ns_list => 'ns1.mixed-all-1.address01.xa/2001:7fe::53' };

    forbid_others;
};

scenario 'MIXED-ALL-2' => sub {
    expect 'A01_ADDR_NOT_GLOBALLY_REACHABLE' => { ns_list => 'ns1.mixed-all-2.address01.xa/198.18.0.31' };
    expect 'A01_DOCUMENTATION_ADDR' => { ns_list => 'ns2.mixed-all-2.address01.xa/2001:db8::127:11:1:32' };
    expect 'A01_LOCAL_USE_ADDR' => { ns_list => 'ns1.mixed-all-2.address01.xa/fe80::127:11:1:31' };
    expect 'A01_GLOBALLY_REACHABLE_ADDR' => { ns_list => 'ns2.mixed-all-2.address01.xa/192.58.128.30' };

    forbid_others;
};

scenario 'NO-NAME-SERVERS' => sub {
    expect 'A01_NO_NAME_SERVERS_FOUND' => {};
    forbid_others;
};

no_more_scenarios;
