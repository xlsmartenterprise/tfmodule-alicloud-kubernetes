# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-06

### Added
- Initial release of ACK Kubernetes cluster module
- Support for managed Kubernetes cluster creation with ACK Standard and Professional specifications
- Instance charging options
  - PostPaid (Pay-As-You-Go) support
  - PrePaid (Subscription) support with auto-renewal
  - Configurable subscription period and period unit
- Multiple node pool support with independent configuration
- Auto-upgrade configuration with selectable channels (stable, rapid, patch)
- Maintenance window scheduling with configurable duration and weekly period
- Audit logging support for cluster operations
- Control plane log retention configuration
- Security features including deletion protection and custom security group support
- Network configuration with custom service CIDR and pod vSwitch support
- Dynamic cluster addon configuration
- Node pool features:
  - Auto-scaling with min/max size configuration
  - Multiple instance type support per node pool
  - Configurable system disk category and size
  - Optional encrypted data disk support
  - AliyunLinux3 image support
  - Containerd runtime support
  - Multiple vSwitch support for high availability