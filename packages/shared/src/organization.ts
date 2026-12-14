import type { OrganizationRole } from "@flows/types";

export const MAX_ORGANIZATIONS_PER_USER = 5;
export const MAX_PENDING_INVITES_PER_ORGANIZATION = 5;

type Role = `${OrganizationRole}`;

const ORGANIZATION_ROLE_RANK: Record<Role, number> = {
  editor: 0,
  admin: 1,
  owner: 2,
};

export const ROLE_LABEL: Record<Role, string> = {
  owner: "Owner",
  admin: "Admin",
  editor: "Editor",
};

type PermissionRule = {
  minRole: Role;
  /** Staff admins in organizations they aren't part of only get READ permissions */
  operation: "READ" | "WRITE";
};

/**
 * What each organization role may do. The backend enforces these in `DbPermissionService`, the
 * dashboard uses them to hide or disable controls.
 */
export const ORGANIZATION_PERMISSIONS = {
  viewContent: { minRole: "editor", operation: "READ" },
  editContent: { minRole: "editor", operation: "WRITE" },
  editSettings: { minRole: "admin", operation: "WRITE" },
  manageMembers: { minRole: "admin", operation: "WRITE" },
  manageOwners: { minRole: "owner", operation: "WRITE" },
  manageEnvironments: { minRole: "admin", operation: "WRITE" },
  manageBilling: { minRole: "admin", operation: "WRITE" },
  openBillingPortal: { minRole: "admin", operation: "WRITE" },
  deleteOrganization: { minRole: "owner", operation: "WRITE" },
} as const satisfies Record<string, PermissionRule>;

export type OrganizationPermission = keyof typeof ORGANIZATION_PERMISSIONS;

/** Whether a member with `role` has `permission`. Null (not a member) never does. */
export const roleHasPermission = (
  role: Role | null | undefined,
  permission: OrganizationPermission,
): boolean =>
  !!role &&
  ORGANIZATION_ROLE_RANK[role] >=
    ORGANIZATION_ROLE_RANK[ORGANIZATION_PERMISSIONS[permission].minRole];

/** Whether staff admins visiting an organization they aren't part of have `permission` */
export const staffHasPermission = (permission: OrganizationPermission): boolean =>
  ORGANIZATION_PERMISSIONS[permission].operation === "READ";
