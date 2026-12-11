locals {
  ip_allow_list = {
    engineers = [
      "154.51.68.102/32",   # Burendo Leeds
      "167.98.124.170/32",  # Burendo London
      "90.222.26.80/32",    # Phil
      "82.28.94.171/32",    # Phil 2
      "86.9.74.13/32",      # Rhys
      "90.240.23.149/32",   # Manu
      "143.58.203.108/32",   # Josh
      "191.101.81.106/32",  # Shahrukh
      "82.10.110.74/32",    # Danny
      "86.173.192.222/32",  # Mathew Munro
      "79.77.197.49/32",    # Jaroslaw Michalski
      "77.100.147.47/32",   # Kirn Chakraborty
      "80.1.86.138/32",     # Ehsan Afzal
    ],
    project_team = [
    ],
    other_stakeholders = [
      "62.253.228.56/32",   # UKHSA gateway
      "86.159.135.80/32",   # Asad
      "62.253.228.2/32",    # 10SC
      "109.153.151.195/32", # Ciara
      "66.249.74.35/32",    # Ciara 2
      "136.226.191.116/32", # Charlotte Brace
      "194.9.112.198/32",   # Ruth Baxter
      "86.11.171.6/32",     # Jason Deakin
      "147.161.236.110/32", # Jason Deakin 2
      "194.9.109.118/32",   # Georgina Milne
      "136.226.167.91/32",  # Emmanuel Ughoo
      "80.41.52.150/32",    # Osazee Ogunje
      "165.225.199.111/32", # Jayne Gilbert
      "90.252.15.44/32",    # Andrew Williams
      "172.27.128.106/32",  # Dan Jendrissek
      "194.9.111.78/32",    # Alexandra Yearbridge
      "86.1.114.97/32",     # Lianne Carolan
      "83.106.25.6/32",     # Jen Smith
      "165.225.197.15/32",  # Jen Smith 2
    ]
    pen_testers = [
    ],
    perf_testers = [
      "165.225.199.107/32", # Mike Elshaw
      "172.25.173.128/26",  # Mike Elshaw's perf runners
    ],
    apim = [
      "18.135.50.191/32", # APIM SIT NAT gateway outbound IP
      "18.133.90.54/32",  # APIM SIT NAT gateway outbound IP (second egress)
    ],
  }
  complete_ip_allow_list = tolist(
    # Cast back to a list for portability
    toset(
      # Cast the whole list to a set
      # to deduplicate any IP addresses
      # This should prevent duplicated IP addresses
      # from being included.
      # Which breaks the load balancers on deployments
      concat(
        # Combine all the sublists since the whole
        # list is used for access to the WAFs
        local.ip_allow_list.engineers,
        local.ip_allow_list.project_team,
        local.ip_allow_list.other_stakeholders,
        local.ip_allow_list.apim,
        # Add pen testers IP addresses only for the `pen` test environment
        local.environment == "pen" ? local.ip_allow_list.pen_testers : [],
        # add perf testers IP addresses only for the `perf` test environment
        local.environment == "perf" ? local.ip_allow_list.perf_testers : [],
      )
    )
  )
}
