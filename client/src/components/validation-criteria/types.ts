export interface Solution {
  id: string;
  name: string;
  abbreviation?: string;
  description?: string;
  tags?: string[];
  isActive?: boolean;
  isSystem?: boolean;
  solutionIcon?: string;
  /** A lucide icon name, shown when there is no graphic (solutionIcon). */
  solutionIconName?: string | null;
  documentationLinkId?: string | null;
  docsRepoConfigId?: string | null;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export interface CriteriaLibrary {
  id: string;
  name: string;
  description?: string;
  solutionIds?: string[];
  isAllSolutions?: boolean;
  isActive?: boolean;
  isSystem?: boolean;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export interface ExpectedOutcome {
  id: string;
  name: string;
  description?: string;
  criteriaIds?: string[];
  solutionIds?: string[];
  isAllSolutions?: boolean;
  isActive?: boolean;
  isSystem?: boolean;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export interface ActionItem {
  id: string;
  name: string;
  description?: string;
  outcomeIds?: string[];
  solutionIds?: string[];
  isAllSolutions?: boolean;
  created_date?: string;
  created_by?: string;
  isActive?: boolean;
  isSystem?: boolean;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export interface ComponentItem {
  id: string;
  name: string;
  description?: string;
  solutionIds?: string[];
  isAllSolutions?: boolean;
  isActive?: boolean;
  isSystem?: boolean;
  created_date?: string;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export interface ValueMapping {
  id: string;
  name: string;
  description?: string;
  solutionIds?: string[];
  isAllSolutions?: boolean;
  isActive?: boolean;
  isSystem?: boolean;
  createdBy?: string;
  createdAt?: string;
  updatedBy?: string;
  updatedAt?: string;
  creatorFirstName?: string;
  creatorLastName?: string;
  creatorEmail?: string;
  updatedByFirstName?: string;
  updatedByLastName?: string;
  updatedByEmail?: string;
  createdByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
  updatedByUser?: {
    firstName?: string | null;
    lastName?: string | null;
    email?: string;
  } | null;
}

export type DialogType = "solution" | "component" | "value-mapping" | "criteria" | "outcome" | "action";

export interface FormData {
  name: string;
  abbreviation: string;
  description: string;
  solutionIds: string[];
  isAllSolutions: boolean;
  tags: string[];
  isActive: boolean;
  isSystem: boolean;
  solutionIcon: string;
  solutionIconName: string;
  documentationLinkId: string | null;
  docsRepoConfigId: string | null;
}

export interface SortConfig {
  key: string;
  direction: 'asc' | 'desc';
}

export interface ValidationCriteriaTabProps {
  solutions: Solution[];
  components: ComponentItem[];
  criteria: CriteriaLibrary[];
  expectedOutcomes: ExpectedOutcome[];
  actionItems: ActionItem[];
  isAdmin: boolean;
  userId?: string;
  onAdd: (type: DialogType, parentId?: string) => void;
  onEdit: (type: DialogType, item: any) => void;
  onDelete: (type: DialogType, id: string) => void;
  getTagColor: (tagName: string) => string;
  getProjectCount: (solutionName: string) => number;
}
