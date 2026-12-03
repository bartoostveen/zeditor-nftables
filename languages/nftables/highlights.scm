(comment) @comment
(string) @string
(variable) @variable.special
(reference) @variable.special
(number) @number
(address) @constant
(ip_prefix) @constant
(operator) @operator
(punctuation) @punctuation.delimiter

["{" "}" "(" ")" "[" "]"] @punctuation.bracket

((word) @keyword
  (#any-of? @keyword
    "table" "chain" "set" "map" "flowtable" "element" "define" "undefine"
    "redefine" "include" "flush" "delete" "add" "create" "insert" "replace"
    "rename" "list" "reset" "destroy" "monitor" "export" "import" "describe"
    "rule" "ruleset" "typeof"))

((word) @keyword.control
  (#any-of? @keyword.control
    "accept" "drop" "reject" "return" "continue" "jump" "goto" "queue" "dup"
    "fwd"))

((word) @type
  (#any-of? @type
    "ip" "ip6" "inet" "arp" "bridge" "netdev" "ipv4_addr" "ipv6_addr"
    "ether_addr" "inet_proto" "inet_service" "ifname" "iface_index"
    "icmp_type" "icmpv6_type" "ct_state" "ct_label" "ct_mark" "classid"))

((word) @property
  (#any-of? @property
    "type" "hook" "priority" "policy" "device" "devices" "flags" "size"
    "timeout" "gc-interval" "auto-merge" "elements" "comment" "length"
    "protocol" "nfproto" "l4proto" "skuid" "skgid" "pkttype" "cpu" "cgroup"
    "time" "day" "hour" "saddr" "daddr" "sport" "dport" "state" "status"
    "expiration" "helper" "direction" "event" "label" "zone" "code" "id"
    "sequence" "version" "hdrlength" "tos" "ttl" "hoplimit" "flowlabel"
    "checksum" "window" "urgptr" "ackseq" "doff" "mtu" "gateway" "secmark"
    "nexthdr" "iif" "iifname" "iiftype" "oif" "oifname" "oiftype" "iifgroup"
    "oifgroup" "interval" "dynamic" "constant"))

((word) @namespace
  (#any-of? @namespace
    "meta" "ct" "tcp" "udp" "udplite" "sctp" "dccp" "icmp" "icmpv6" "igmp"
    "esp" "ah" "comp" "vlan" "ether" "frag" "hbh" "mh" "rt" "dst" "exthdr"
    "fib" "osf" "socket" "numgen" "jhash" "symhash"))

((word) @function
  (#any-of? @function
    "log" "masquerade" "snat" "dnat" "redirect" "tproxy" "notrack" "meter"
    "flow" "counter" "quota" "limit" "synproxy" "mark" "dscp" "ecn" "nftrace"
    "prefix" "level" "group" "snaplen" "queue-threshold" "with" "to" "from"
    "over" "until" "burst" "rate" "random" "fully-random" "persistent"
    "bytes" "packets" "used" "name"))

((word) @constant.builtin
  (#any-of? @constant.builtin
    "ingress" "egress" "prerouting" "input" "forward" "output" "postrouting"
    "filter" "route" "nat"))

((word) @constant
  (#any-of? @constant
    "established" "related" "new" "invalid" "untracked" "syn" "ack" "fin"
    "rst" "psh" "urg" "cwr" "ecn-echo" "echo-request" "echo-reply"
    "destination-unreachable" "time-exceeded" "nd-neighbor-solicit"
    "nd-neighbor-advert" "nd-router-solicit" "nd-router-advert" "lo"
    "unicast" "broadcast" "multicast" "host" "otherhost" "second" "minute"
    "week" "kbytes" "mbytes" "gbytes"))

((word) @operator
  (#any-of? @operator
    "and" "or" "xor" "eq" "ne" "lt" "gt" "le" "ge" "lshift" "rshift" "not"))

((word) @boolean
  (#any-of? @boolean "exists" "missing" "yes" "no" "on" "off"))