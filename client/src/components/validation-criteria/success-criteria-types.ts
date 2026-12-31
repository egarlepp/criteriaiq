export interface Product {
  id: string;
  name: string;
  description?: string;
  isActive?: boolean;
  tags?: string[];
  solutionIcon?: string;
}

export interface ComponentEntity {
  id: string;
  productId: string;
  name: string;
  description?: string;
}

export interface CriteriaLibrary {
  id: string;
  productId: string;
  name: string;
  description?: string;
}

export interface ExpectedOutcome {
  id: string;
  criteriaId: string;
  name: string;
  description?: string;
}

export interface ActionItem {
  id: string;
  expectedOutcomeId: string;
  name: string;
  description?: string;
}

export interface SuccessCriteria {
  id?: string;
  projectId?: string;
  productId?: string | null;
  productName: string;
  componentId?: string | null;
  componentName?: string;
  valueMappingId?: string | null;
  valueMappingName?: string | null;
  criterion: string;
  expectedOutcome: string;
  actionItem: string;
  status: string;
  /** must_have (default) or nice_to_have; see shared/value-journey.ts. */
  priority?: string;
  criteriaId: string | null;
  expectedOutcomeId: string | null;
  actionItemId: string | null;
  notes?: string | null;
  isActive?: boolean;
  lineNumber?: number | null;
  tempId?: string;
  // Inner flags are optional because callers (template loading,
  // form initialization) populate only the subset of fields they
  // know about. The form reads them with optional chaining.
  activeFields?: {
    component?: boolean;
    valueMapping?: boolean;
    expectedOutcome?: boolean;
    actionItem?: boolean;
  };
  showHiddenFields?: {
    component?: boolean;
    criteria?: boolean;
    expectedOutcome?: boolean;
    actionItem?: boolean;
  };
}

export interface SuccessCriteriaFormProps {
  criteria: Partial<SuccessCriteria>[];
  onChange: (criteria: Partial<SuccessCriteria>[]) => void;
  selectedSolutions?: string[];
  showExistingCriteria?: boolean;
  dependencyCount?: number;
  projectDependencies?: {
    id: string;
    showOnSuccessCriteria?: boolean;
    successCriteriaId?: string | null;
    successCriteriaIds?: string[] | null;
    [key: string]: any;
  }[];
}
