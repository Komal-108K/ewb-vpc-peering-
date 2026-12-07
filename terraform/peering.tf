############################################################
# Peering + routes (workbook pp.9-10)
# Everything here is gated by var.enable_peering so you can first
# capture the BASELINE failure (Test 01) and then turn peering on.
############################################################

# Request (VPC A = requester) ... and accept (VPC B = accepter).
# Same account + same Region, so the request is auto-accepted by the
# aws_vpc_peering_connection_accepter resource below.
resource "aws_vpc_peering_connection" "a_b" {
  count = var.enable_peering ? 1 : 0

  vpc_id      = aws_vpc.a.id # requester
  peer_vpc_id = aws_vpc.b.id # accepter
  # peer_owner_id / peer_region omitted: same account, same Region
  auto_accept = false

  tags = { Name = "ewb-a-b-peer" }
}

resource "aws_vpc_peering_connection_accepter" "a_b" {
  count = var.enable_peering ? 1 : 0

  vpc_peering_connection_id = aws_vpc_peering_connection.a_b[0].id
  auto_accept               = true

  tags = { Name = "ewb-a-b-peer" }
}

# ewb-rt-a-private: App-A -> VPC B
resource "aws_route" "a_private_to_b" {
  count = var.enable_peering ? 1 : 0

  route_table_id            = aws_route_table.a_private.id
  destination_cidr_block    = local.vpc_b_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b[0].id

  depends_on = [aws_vpc_peering_connection_accepter.a_b]
}

# ewb-rt-b-private: return path to VPC A
resource "aws_route" "b_private_to_a" {
  count = var.enable_peering ? 1 : 0

  route_table_id            = aws_route_table.b_private.id
  destination_cidr_block    = local.vpc_a_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b[0].id

  depends_on = [aws_vpc_peering_connection_accepter.a_b]
}

# ewb-rt-a-public: bastion -> VPC B (needed for ProxyJump to App-B)
resource "aws_route" "a_public_to_b" {
  count = var.enable_peering ? 1 : 0

  route_table_id            = aws_route_table.a_public.id
  destination_cidr_block    = local.vpc_b_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.a_b[0].id

  depends_on = [aws_vpc_peering_connection_accepter.a_b]
}
