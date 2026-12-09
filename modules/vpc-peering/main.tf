resource "aws_vpc_peering_connection" "peering" {
  vpc_id      = var.requester_vpc_id
  peer_vpc_id = var.accepter_vpc_id

  auto_accept = true

  tags = {
    Name        = var.peering_name
    Environment = var.environment
  }
}
