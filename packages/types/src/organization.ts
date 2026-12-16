export enum OrganizationSubscriptionPlan {
  FREE = "free",
  PRO = "pro",
  CUSTOM = "custom",
}

/**
 * A member's role in an organization. Owners have every right, Admins manage the organization
 * (members, environments, billing, security) and Editors work on content.
 */
export enum OrganizationRole {
  OWNER = "owner",
  ADMIN = "admin",
  EDITOR = "editor",
}
